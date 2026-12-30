#include "capora/presentation/http_server.hpp"

#include <algorithm>
#include <cctype>
#include <iostream>
#include <sstream>
#include <thread>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <winsock2.h>
#include <ws2tcpip.h>
#pragma comment(lib, "ws2_32.lib")
using SocketType = SOCKET;
constexpr SocketType kInvalidSocket = INVALID_SOCKET;
inline void close_socket(SocketType s) { closesocket(s); }
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
using SocketType = int;
constexpr SocketType kInvalidSocket = -1;
inline void close_socket(SocketType s) { close(s); }
#endif

namespace capora::presentation {

HttpServer::HttpServer(data::DatabaseStore& store, int port)
    : store_(store), port_(port) {}

HttpServer::~HttpServer() {
    stop();
}

void HttpServer::stop() {
    running_ = false;
    if (listen_socket_ != static_cast<uintptr_t>(-1)) {
        close_socket(static_cast<SocketType>(listen_socket_));
        listen_socket_ = static_cast<uintptr_t>(-1);
    }
#ifdef _WIN32
    WSACleanup();
#endif
}

bool HttpServer::start() {
#ifdef _WIN32
    WSADATA wsa{};
    if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
        std::cerr << "WSAStartup failed\n";
        return false;
    }
#endif

    SocketType sock = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (sock == kInvalidSocket) {
        std::cerr << "Failed to create socket\n";
        return false;
    }

    int opt = 1;
    setsockopt(sock, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = INADDR_ANY;
    addr.sin_port = htons(static_cast<uint16_t>(port_));

    if (bind(sock, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) != 0) {
        std::cerr << "Failed to bind port " << port_ << "\n";
        close_socket(sock);
        return false;
    }

    if (listen(sock, 64) != 0) {
        std::cerr << "Failed to listen on port " << port_ << "\n";
        close_socket(sock);
        return false;
    }

    listen_socket_ = static_cast<uintptr_t>(sock);
    running_ = true;
    std::cout << "CAPORA C++ REST API listening on http://0.0.0.0:" << port_ << std::endl;

    while (running_) {
        sockaddr_in client_addr{};
        socklen_t client_len = sizeof(client_addr);
        SocketType client = accept(sock, reinterpret_cast<sockaddr*>(&client_addr), &client_len);
        if (client == kInvalidSocket) {
            if (!running_) break;
            continue;
        }
        std::thread([this, c = static_cast<uintptr_t>(client)]() {
            handle_client(c);
        }).detach();
    }
    return true;
}

std::string HttpServer::url_decode(const std::string& s) {
    std::string out;
    for (size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '%' && i + 2 < s.size()) {
            int val = 0;
            std::istringstream iss(s.substr(i + 1, 2));
            if (iss >> std::hex >> val) {
                out += static_cast<char>(val);
                i += 2;
                continue;
            }
        } else if (s[i] == '+') {
            out += ' ';
            continue;
        }
        out += s[i];
    }
    return out;
}

std::map<std::string, std::string> HttpServer::parse_query(const std::string& query_str) {
    std::map<std::string, std::string> params;
    std::istringstream iss(query_str);
    std::string pair;
    while (std::getline(iss, pair, '&')) {
        auto eq = pair.find('=');
        if (eq != std::string::npos) {
            params[url_decode(pair.substr(0, eq))] = url_decode(pair.substr(eq + 1));
        }
    }
    return params;
}

void HttpServer::handle_client(uintptr_t client_socket_raw) {
    SocketType client = static_cast<SocketType>(client_socket_raw);
    std::string raw_req;
    char buf[4096];

    size_t header_end = std::string::npos;
    size_t content_length = 0;

    while (true) {
        int n = recv(client, buf, sizeof(buf), 0);
        if (n <= 0) break;
        raw_req.append(buf, n);
        if (header_end == std::string::npos) {
            header_end = raw_req.find("\r\n\r\n");
            if (header_end != std::string::npos) {
                std::string headers = raw_req.substr(0, header_end);
                std::string lower_headers = headers;
                std::transform(lower_headers.begin(), lower_headers.end(), lower_headers.begin(),
                               [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
                auto cl_pos = lower_headers.find("content-length:");
                if (cl_pos != std::string::npos) {
                    auto line_end = lower_headers.find("\r\n", cl_pos);
                    std::string val = lower_headers.substr(cl_pos + 15, line_end - (cl_pos + 15));
                    try { content_length = static_cast<size_t>(std::stoul(val)); } catch (...) {}
                }
            }
        }
        if (header_end != std::string::npos && raw_req.size() >= header_end + 4 + content_length) {
            break;
        }
    }

    if (header_end == std::string::npos) {
        close_socket(client);
        return;
    }

    std::istringstream req_stream(raw_req.substr(0, header_end));
    std::string method, target, version;
    req_stream >> method >> target >> version;
    std::string body = raw_req.substr(header_end + 4, content_length);

    data::ApiResult res;
    if (method == "OPTIONS") {
        res = {204, json::Value(nullptr)};
    } else {
        try {
            res = route(method, target, body);
        } catch (const std::exception& ex) {
            json::Object err;
            err["error"] = ex.what();
            res = {400, json::Value(std::move(err))};
        }
    }

    std::string resp_body = (res.status_code == 204) ? "" : res.body.dump();
    std::string status_text = "OK";
    if (res.status_code == 201) status_text = "Created";
    else if (res.status_code == 204) status_text = "No Content";
    else if (res.status_code == 400) status_text = "Bad Request";
    else if (res.status_code == 401) status_text = "Unauthorized";
    else if (res.status_code == 404) status_text = "Not Found";
    else if (res.status_code == 409) status_text = "Conflict";

    std::ostringstream http_resp;
    http_resp << "HTTP/1.1 " << res.status_code << " " << status_text << "\r\n"
              << "Content-Type: application/json; charset=utf-8\r\n"
              << "Access-Control-Allow-Origin: *\r\n"
              << "Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS\r\n"
              << "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
              << "Content-Length: " << resp_body.size() << "\r\n"
              << "Connection: close\r\n\r\n"
              << resp_body;

    const std::string out = http_resp.str();
    size_t sent = 0;
    while (sent < out.size()) {
        int n = send(client, out.data() + sent, static_cast<int>(out.size() - sent), 0);
        if (n <= 0) break;
        sent += static_cast<size_t>(n);
    }
    close_socket(client);
}

data::ApiResult HttpServer::route(const std::string& method, const std::string& target, const std::string& body) {
    std::string path = target;
    std::map<std::string, std::string> query;
    auto qpos = target.find('?');
    if (qpos != std::string::npos) {
        path = target.substr(0, qpos);
        query = parse_query(target.substr(qpos + 1));
    }

    auto parse_body = [&]() -> json::Value {
        if (body.empty()) return json::Value(json::Object{});
        return json::parse(body);
    };

    if (method == "GET" && (path == "/health" || path == "/")) return store_.get_health();
    if (method == "GET" && path == "/stats") return store_.get_stats();

    // Auth & Users
    if (method == "POST" && path == "/auth/register") return store_.register_user(parse_body());
    if (method == "POST" && path == "/auth/login") return store_.login_user(parse_body());
    if (method == "POST" && path == "/auth/logout") {
        json::Object ok;
        ok["status"] = "logged_out";
        return {200, json::Value(std::move(ok))};
    }
    if (method == "PUT" && path.rfind("/auth/profile/", 0) == 0) {
        return store_.update_profile(url_decode(path.substr(14)), parse_body());
    }
    if (method == "GET" && path == "/users") return store_.list_users();

    // Shelters
    if (method == "GET" && path == "/shelters") {
        bool only_open = query["onlyOpen"] == "true";
        return store_.list_shelters(query["q"], query["district"], only_open);
    }
    if (method == "POST" && path == "/shelters") return store_.create_shelter(parse_body());
    if ((method == "PUT" || method == "PATCH") && path.rfind("/shelters/", 0) == 0) {
        std::string rest = path.substr(10);
        auto cap_pos = rest.find("/capacity");
        if (cap_pos != std::string::npos) {
            return store_.update_shelter_capacity(rest.substr(0, cap_pos), parse_body());
        }
        return store_.update_shelter(rest, parse_body());
    }
    if (method == "DELETE" && path.rfind("/shelters/", 0) == 0) {
        return store_.delete_shelter(path.substr(10));
    }

    // Bookings
    if (method == "GET" && path == "/bookings") return store_.list_bookings();
    if (method == "POST" && path == "/bookings") return store_.create_booking(parse_body());
    if (method == "POST" && path.rfind("/bookings/", 0) == 0 && path.find("/cancel") != std::string::npos) {
        std::string id = path.substr(10, path.find("/cancel") - 10);
        return store_.cancel_booking(id);
    }

    // Resources
    if (method == "GET" && path == "/resources") {
        return store_.list_resources(query["shelterId"], query["category"]);
    }
    if (method == "POST" && path == "/resources") return store_.create_resource(parse_body());
    if (method == "PUT" && path.rfind("/resources/", 0) == 0) {
        return store_.update_resource(path.substr(11), parse_body());
    }
    if (method == "DELETE" && path.rfind("/resources/", 0) == 0) {
        return store_.delete_resource(path.substr(11));
    }

    // Emergency Alerts
    if (method == "GET" && path == "/alerts") {
        return store_.list_alerts(query["active"] == "true");
    }
    if (method == "POST" && path == "/alerts") return store_.create_alert(parse_body());
    if (method == "DELETE" && path.rfind("/alerts/", 0) == 0) {
        return store_.delete_alert(path.substr(8));
    }

    // Guidelines & Protocols
    if (method == "GET" && path == "/guidelines") return store_.list_guidelines();
    if (method == "GET" && path == "/response-protocols") return store_.list_response_protocols();

    json::Object err;
    err["error"] = "Endpoint not found: " + method + " " + path;
    return {404, json::Value(std::move(err))};
}

} // namespace capora::presentation
