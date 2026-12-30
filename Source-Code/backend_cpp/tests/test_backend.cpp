#include <cassert>
#include <filesystem>
#include <iostream>
#include "capora/data/database_store.hpp"
#include "capora/json.hpp"

int main() {
    const std::string test_db = "backend_cpp/tests/test_capora_db.json";
    std::filesystem::remove(test_db);

    capora::data::DatabaseStore store(test_db);

    // 1. Health & Stats
    auto health = store.get_health();
    assert(health.status_code == 200);
    assert(health.body.get("status").as_string() == "ok");

    auto stats = store.get_stats();
    assert(stats.status_code == 200);
    assert(stats.body.get("totalShelters").as_int() >= 5);

    // 2. Register & Login
    capora::json::Object reg;
    reg["name"] = "Test Responder";
    reg["email"] = "test@capora.org";
    reg["password"] = "Secret@123";
    reg["phone"] = "+94770000000";
    auto reg_res = store.register_user(capora::json::Value(reg));
    assert(reg_res.status_code == 201);

    capora::json::Object login;
    login["email"] = "test@capora.org";
    login["password"] = "Secret@123";
    auto login_res = store.login_user(capora::json::Value(login));
    assert(login_res.status_code == 200);
    assert(login_res.body.get("email").as_string() == "test@capora.org");

    // 3. Booking automatically updates shelter occupied count
    auto shelters_before = store.list_shelters("", "", false);
    int sh1_occ_before = shelters_before.body.as_array()[0].get("occupied").as_int();

    capora::json::Object bk;
    bk["shelterId"] = "SH-001";
    bk["residentName"] = "Unit Test Family";
    bk["members"] = 5;
    bk["contact"] = "+94771112222";
    auto bk_res = store.create_booking(capora::json::Value(bk));
    assert(bk_res.status_code == 201);

    auto shelters_after = store.list_shelters("", "", false);
    int sh1_occ_after = shelters_after.body.as_array()[0].get("occupied").as_int();
    assert(sh1_occ_after == sh1_occ_before + 5);

    // 4. Guidelines & Protocols
    assert(store.list_guidelines().body.as_array().size() >= 4);
    assert(store.list_response_protocols().body.as_array().size() == 3);

    std::filesystem::remove(test_db);
    std::cout << "All CAPORA C++ backend tests passed!" << std::endl;
    return 0;
}
