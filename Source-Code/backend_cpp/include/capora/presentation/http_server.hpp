#pragma once

#include <atomic>
#include <string>
#include "capora/data/database_store.hpp"

namespace capora::presentation {

class HttpServer {
public:
    HttpServer(data::DatabaseStore& store, int port);
    ~HttpServer();

    bool start();
    void stop();

private:
    data::DatabaseStore& store_;
    int port_;
    std::atomic<bool> running_{false};
    uintptr_t listen_socket_{static_cast<uintptr_t>(-1)};

    void handle_client(uintptr_t client_socket);
    data::ApiResult route(const std::string& method, const std::string& target, const std::string& body);

    static std::string url_decode(const std::string& s);
    static std::map<std::string, std::string> parse_query(const std::string& query_str);
};

} // namespace capora::presentation
