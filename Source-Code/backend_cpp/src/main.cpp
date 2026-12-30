#include <cstdlib>
#include <iostream>
#include <string>
#include "capora/data/database_store.hpp"
#include "capora/presentation/http_server.hpp"

int main() {
    int port = 8080;
    if (const char* env_port = std::getenv("CAPORA_PORT")) {
        try {
            int p = std::stoi(env_port);
            if (p > 0 && p < 65536) port = p;
        } catch (...) {}
    }

    std::string db_path = "backend_cpp/data/capora_db.json";
    if (const char* env_db = std::getenv("CAPORA_DB_PATH")) {
        db_path = env_db;
    }

    capora::data::DatabaseStore store(db_path);
    capora::presentation::HttpServer server(store, port);

    std::cout << "Starting CAPORA Emergency Shelter Backend..." << std::endl;
    if (!server.start()) {
        std::cerr << "Server failed to start on port " << port << std::endl;
        return 1;
    }
    return 0;
}
