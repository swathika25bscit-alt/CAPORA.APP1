#pragma once

#include <mutex>
#include <optional>
#include <string>
#include <vector>
#include "capora/domain/entities.hpp"
#include "capora/json.hpp"

namespace capora::data {

struct ApiResult {
    int status_code = 200;
    json::Value body;
};

class DatabaseStore {
public:
    explicit DatabaseStore(std::string db_path);

    // Health & Stats
    ApiResult get_health() const;
    ApiResult get_stats() const;

    // Auth & Users
    ApiResult register_user(const json::Value& payload);
    ApiResult login_user(const json::Value& payload);
    ApiResult update_profile(const std::string& user_id, const json::Value& payload);
    ApiResult list_users() const;

    // Shelters
    ApiResult list_shelters(const std::string& query = "", const std::string& district = "", bool only_open = false) const;
    ApiResult create_shelter(const json::Value& payload);
    ApiResult update_shelter(const std::string& id, const json::Value& payload);
    ApiResult update_shelter_capacity(const std::string& id, const json::Value& payload);
    ApiResult delete_shelter(const std::string& id);

    // Bookings
    ApiResult list_bookings() const;
    ApiResult create_booking(const json::Value& payload);
    ApiResult cancel_booking(const std::string& id);

    // Resources
    ApiResult list_resources(const std::string& shelter_id = "", const std::string& category = "") const;
    ApiResult create_resource(const json::Value& payload);
    ApiResult update_resource(const std::string& id, const json::Value& payload);
    ApiResult delete_resource(const std::string& id);

    // Emergency Alerts
    ApiResult list_alerts(bool only_active = false) const;
    ApiResult create_alert(const json::Value& payload);
    ApiResult delete_alert(const std::string& id);

    // Guidelines & Response Protocols
    ApiResult list_guidelines() const;
    ApiResult list_response_protocols() const;

private:
    std::string db_path_;
    mutable std::mutex mutex_;

    std::vector<domain::User> users_;
    std::vector<domain::Shelter> shelters_;
    std::vector<domain::Booking> bookings_;
    std::vector<domain::ResourceItem> resources_;
    std::vector<domain::EmergencyAlert> alerts_;

    void load_or_seed();
    void save_locked() const;
    void seed_defaults();

    static std::string hash_password(const std::string& raw);
    static std::string now_iso();
    static std::string next_id(const std::string& prefix, size_t count);
    static std::string to_lower(std::string s);
};

} // namespace capora::data
