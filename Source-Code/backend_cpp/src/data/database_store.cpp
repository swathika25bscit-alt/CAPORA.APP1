#include "capora/data/database_store.hpp"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <sstream>

namespace capora::data {

namespace fs = std::filesystem;

DatabaseStore::DatabaseStore(std::string db_path) : db_path_(std::move(db_path)) {
    load_or_seed();
}

std::string DatabaseStore::to_lower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return s;
}

std::string DatabaseStore::now_iso() {
    auto now = std::chrono::system_clock::now();
    std::time_t t = std::chrono::system_clock::to_time_t(now);
    std::tm tm_utc{};
#ifdef _WIN32
    gmtime_s(&tm_utc, &t);
#else
    gmtime_r(&t, &tm_utc);
#endif
    std::ostringstream oss;
    oss << std::put_time(&tm_utc, "%Y-%m-%dT%H:%M:%SZ");
    return oss.str();
}

std::string DatabaseStore::next_id(const std::string& prefix, size_t count) {
    std::ostringstream oss;
    oss << prefix << "-" << std::setw(3) << std::setfill('0') << (count + 1);
    return oss.str();
}

std::string DatabaseStore::hash_password(const std::string& raw) {
    // Salted FNV-1a 64-bit double-round hex digest for lightweight deterministic storage
    const std::string salted = "capora_salt_2026:" + raw;
    uint64_t h1 = 14695981039346656037ULL;
    uint64_t h2 = 1099511628211ULL;
    for (unsigned char c : salted) {
        h1 ^= c;
        h1 *= 1099511628211ULL;
        h2 = (h2 * 1315423911ULL) ^ (c + 0x9e3779b97f4a7c15ULL);
    }
    std::ostringstream oss;
    oss << std::hex << std::setw(16) << std::setfill('0') << h1
        << std::setw(16) << std::setfill('0') << h2;
    return oss.str();
}

void DatabaseStore::load_or_seed() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (fs::exists(db_path_)) {
        try {
            std::ifstream ifs(db_path_);
            std::ostringstream buf;
            buf << ifs.rdbuf();
            auto root = json::parse(buf.str());
            for (const auto& v : root.get("users").as_array()) users_.push_back(domain::User::from_json(v));
            for (const auto& v : root.get("shelters").as_array()) shelters_.push_back(domain::Shelter::from_json(v));
            for (const auto& v : root.get("bookings").as_array()) bookings_.push_back(domain::Booking::from_json(v));
            for (const auto& v : root.get("resources").as_array()) resources_.push_back(domain::ResourceItem::from_json(v));
            for (const auto& v : root.get("alerts").as_array()) alerts_.push_back(domain::EmergencyAlert::from_json(v));
            if (!shelters_.empty()) return;
        } catch (...) {
            // Fall through to seed if file is corrupt
        }
    }
    seed_defaults();
    save_locked();
}

void DatabaseStore::save_locked() const {
    auto parent = fs::path(db_path_).parent_path();
    if (!parent.empty() && !fs::exists(parent)) {
        fs::create_directories(parent);
    }
    json::Object root;

    json::Array u_arr;
    for (const auto& u : users_) u_arr.push_back(u.to_storage_json());
    root["users"] = json::Value(std::move(u_arr));

    json::Array s_arr;
    for (const auto& s : shelters_) s_arr.push_back(s.to_json());
    root["shelters"] = json::Value(std::move(s_arr));

    json::Array b_arr;
    for (const auto& b : bookings_) b_arr.push_back(b.to_json());
    root["bookings"] = json::Value(std::move(b_arr));

    json::Array r_arr;
    for (const auto& r : resources_) r_arr.push_back(r.to_json());
    root["resources"] = json::Value(std::move(r_arr));

    json::Array a_arr;
    for (const auto& a : alerts_) a_arr.push_back(a.to_json());
    root["alerts"] = json::Value(std::move(a_arr));

    std::ofstream ofs(db_path_, std::ios::trunc);
    ofs << json::Value(std::move(root)).dump(2);
}

void DatabaseStore::seed_defaults() {
    users_ = {
        {"USR-001", "CAPORA Coordinator", "admin@capora.org", hash_password("Admin@123"), "Coordinator", "+94-11-2691111", true},
        {"USR-002", "Field Responder", "responder@capora.org", hash_password("Rescue@123"), "Responder", "+94-11-2692222", true},
    };

    shelters_ = {
        {"SH-001", "Central Relief Camp", "12, Gandhi Road", "Colombo", 500, 342, 6.9271, 79.8612, true, {"Water", "Food", "Medical", "Blankets"}, "+94-11-2441001"},
        {"SH-002", "Northside Community Hall", "45, Main Street", "Colombo", 250, 250, 6.9430, 79.8584, true, {"Water", "Food"}, "+94-11-2441002"},
        {"SH-003", "Riverside School Shelter", "8, River Bend", "Gampaha", 400, 120, 7.0430, 79.9930, true, {"Water", "Food", "Medical", "Sanitation"}, "+94-33-2221003"},
        {"SH-004", "Hilltop Temple Refuge", "Kandy Road", "Kandy", 180, 64, 7.2906, 80.6337, true, {"Food", "Blankets"}, "+94-81-2221004"},
        {"SH-005", "Coastal Safe Haven", "22, Beach Front", "Galle", 320, 95, 6.0535, 80.2210, true, {"Water", "Food", "Medical", "Power"}, "+94-91-2221005"},
    };

    resources_ = {
        {"RES-001", "SH-001", "Central Relief Camp", "Water", "Drinking Water Bottles (1L)", 1200, "bottles", 200, now_iso()},
        {"RES-002", "SH-001", "Central Relief Camp", "Food", "Dry Ration Packs", 450, "packs", 100, now_iso()},
        {"RES-003", "SH-001", "Central Relief Camp", "Medicine", "First Aid & Trauma Kits", 45, "kits", 15, now_iso()},
        {"RES-004", "SH-002", "Northside Community Hall", "Water", "Drinking Water Cans (20L)", 14, "cans", 20, now_iso()},
        {"RES-005", "SH-003", "Riverside School Shelter", "Supplies", "Thermal Blankets", 300, "units", 50, now_iso()},
        {"RES-006", "SH-004", "Hilltop Temple Refuge", "Medicine", "Oral Rehydration Salts", 180, "sachets", 40, now_iso()},
    };

    alerts_ = {
        {"ALT-001", "Flash Flood Warning — Kelani Basin", "Rising river levels detected. Residents in low-lying zones should relocate to Central Relief Camp or Riverside School Shelter.", "Critical", "Colombo", now_iso(), true},
        {"ALT-002", "Northside Hall at Full Capacity", "Northside Community Hall has reached 100% capacity. Redirect incoming evacuees to SH-001 or SH-003.", "Warning", "Colombo", now_iso(), true},
        {"ALT-003", "Medical Supply Convoy Dispatched", "Additional first aid kits and drinking water en route to Gampaha and Kandy shelters.", "Advisory", "All Districts", now_iso(), true},
    };

    bookings_ = {
        {"BK-001", "SH-001", "Central Relief Camp", "Nimal Perera", 4, "+94-77-5550101", "Confirmed", now_iso()},
        {"BK-002", "SH-003", "Riverside School Shelter", "Kavitha Silva", 3, "+94-71-5550102", "Confirmed", now_iso()},
    };
}

ApiResult DatabaseStore::get_health() const {
    json::Object obj;
    obj["status"] = "ok";
    obj["service"] = "CAPORA C++ Backend";
    obj["version"] = "1.0.0";
    obj["timestamp"] = now_iso();
    return {200, json::Value(std::move(obj))};
}

ApiResult DatabaseStore::get_stats() const {
    std::lock_guard<std::mutex> lock(mutex_);
    int total_capacity = 0;
    int total_occupied = 0;
    int open_shelters = 0;
    int full_shelters = 0;
    for (const auto& s : shelters_) {
        total_capacity += s.capacity;
        total_occupied += s.occupied;
        if (s.status() == "Open") ++open_shelters;
        if (s.status() == "Full") ++full_shelters;
    }
    int total_available = total_capacity > total_occupied ? total_capacity - total_occupied : 0;
    int active_alerts = 0;
    for (const auto& a : alerts_) {
        if (a.active) ++active_alerts;
    }
    int low_resources = 0;
    for (const auto& r : resources_) {
        if (r.quantity <= r.min_threshold) ++low_resources;
    }

    json::Object obj;
    obj["totalShelters"] = static_cast<int>(shelters_.size());
    obj["openShelters"] = open_shelters;
    obj["fullShelters"] = full_shelters;
    obj["totalCapacity"] = total_capacity;
    obj["totalOccupied"] = total_occupied;
    obj["totalAvailable"] = total_available;
    obj["activeAlerts"] = active_alerts;
    obj["totalResources"] = static_cast<int>(resources_.size());
    obj["lowStockResources"] = low_resources;
    obj["totalBookings"] = static_cast<int>(bookings_.size());
    return {200, json::Value(std::move(obj))};
}

ApiResult DatabaseStore::register_user(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string name = payload.get("name").as_string();
    const std::string email = to_lower(payload.get("email").as_string());
    const std::string password = payload.get("password").as_string();
    const std::string phone = payload.get("phone").as_string();
    const std::string role = payload.get("role").as_string("Responder");

    if (name.empty() || email.find('@') == std::string::npos || password.size() < 6) {
        json::Object err;
        err["error"] = "Valid name, email, and password (min 6 chars) are required";
        return {400, json::Value(std::move(err))};
    }

    for (const auto& u : users_) {
        if (to_lower(u.email) == email) {
            json::Object err;
            err["error"] = "An account with this email already exists";
            return {409, json::Value(std::move(err))};
        }
    }

    domain::User user;
    user.id = next_id("USR", users_.size());
    user.name = name;
    user.email = email;
    user.password_hash = hash_password(password);
    user.role = role;
    user.phone = phone;
    user.active = true;
    users_.push_back(user);
    save_locked();
    return {201, user.to_public_json()};
}

ApiResult DatabaseStore::login_user(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string email = to_lower(payload.get("email").as_string());
    const std::string password = payload.get("password").as_string();

    if (email.find('@') == std::string::npos || password.empty()) {
        json::Object err;
        err["error"] = "Email and password are required";
        return {400, json::Value(std::move(err))};
    }

    const std::string hashed = hash_password(password);
    for (const auto& u : users_) {
        if (to_lower(u.email) == email) {
            if (u.password_hash != hashed) {
                json::Object err;
                err["error"] = "Invalid email or password";
                return {401, json::Value(std::move(err))};
            }
            return {200, u.to_public_json()};
        }
    }

    // Auto-provision demo responder if not registered yet? No: enforce real registration or seeded accounts,
    // but return clear 401 so Flutter can show helpful feedback or fall back cleanly if offline.
    json::Object err;
    err["error"] = "Account not found. Please register first.";
    return {401, json::Value(std::move(err))};
}

ApiResult DatabaseStore::update_profile(const std::string& user_id, const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& u : users_) {
        if (u.id == user_id || to_lower(u.email) == to_lower(user_id)) {
            if (!payload.get("name").as_string().empty()) u.name = payload.get("name").as_string();
            if (!payload.get("phone").as_string().empty()) u.phone = payload.get("phone").as_string();
            if (!payload.get("role").as_string().empty()) u.role = payload.get("role").as_string();
            save_locked();
            return {200, u.to_public_json()};
        }
    }
    json::Object err;
    err["error"] = "User not found";
    return {404, json::Value(std::move(err))};
}

ApiResult DatabaseStore::list_users() const {
    std::lock_guard<std::mutex> lock(mutex_);
    json::Array arr;
    for (const auto& u : users_) arr.push_back(u.to_public_json());
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::list_shelters(const std::string& query, const std::string& district, bool only_open) const {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string q = to_lower(query);
    const std::string d = to_lower(district);
    json::Array arr;
    for (const auto& s : shelters_) {
        if (only_open && s.status() != "Open") continue;
        if (!d.empty() && d != "all" && to_lower(s.district) != d) continue;
        if (!q.empty()) {
            const bool match = to_lower(s.name).find(q) != std::string::npos ||
                               to_lower(s.address).find(q) != std::string::npos ||
                               to_lower(s.district).find(q) != std::string::npos;
            if (!match) continue;
        }
        arr.push_back(s.to_json());
    }
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::create_shelter(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    domain::Shelter s = domain::Shelter::from_json(payload);
    if (s.name.empty() || s.capacity <= 0) {
        json::Object err;
        err["error"] = "Shelter name and positive capacity are required";
        return {400, json::Value(std::move(err))};
    }
    if (s.id.empty()) s.id = next_id("SH", shelters_.size());
    if (s.occupied < 0) s.occupied = 0;
    if (s.occupied > s.capacity) s.occupied = s.capacity;
    shelters_.push_back(s);
    save_locked();
    return {201, s.to_json()};
}

ApiResult DatabaseStore::update_shelter(const std::string& id, const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& s : shelters_) {
        if (s.id == id) {
            if (!payload.get("name").as_string().empty()) s.name = payload.get("name").as_string();
            if (!payload.get("address").as_string().empty()) s.address = payload.get("address").as_string();
            if (!payload.get("district").as_string().empty()) s.district = payload.get("district").as_string();
            if (payload.get("capacity").is_number()) s.capacity = std::max(1, payload.get("capacity").as_int());
            if (payload.get("occupied").is_number()) s.occupied = std::clamp(payload.get("occupied").as_int(), 0, s.capacity);
            if (payload.get("active").is_bool()) s.active = payload.get("active").as_bool();
            if (payload.get("resources").is_array()) {
                s.resources.clear();
                for (const auto& r : payload.get("resources").as_array()) s.resources.push_back(r.as_string());
            }
            save_locked();
            return {200, s.to_json()};
        }
    }
    json::Object err;
    err["error"] = "Shelter not found";
    return {404, json::Value(std::move(err))};
}

ApiResult DatabaseStore::update_shelter_capacity(const std::string& id, const json::Value& payload) {
    return update_shelter(id, payload);
}

ApiResult DatabaseStore::delete_shelter(const std::string& id) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = std::remove_if(shelters_.begin(), shelters_.end(), [&](const auto& s) { return s.id == id; });
    if (it == shelters_.end()) {
        json::Object err;
        err["error"] = "Shelter not found";
        return {404, json::Value(std::move(err))};
    }
    shelters_.erase(it, shelters_.end());
    save_locked();
    json::Object ok;
    ok["deleted"] = id;
    return {200, json::Value(std::move(ok))};
}

ApiResult DatabaseStore::list_bookings() const {
    std::lock_guard<std::mutex> lock(mutex_);
    json::Array arr;
    for (const auto& b : bookings_) arr.push_back(b.to_json());
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::create_booking(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    domain::Booking b = domain::Booking::from_json(payload);
    if (b.shelter_id.empty() || b.resident_name.empty() || b.members <= 0) {
        json::Object err;
        err["error"] = "shelterId, residentName, and positive members count are required";
        return {400, json::Value(std::move(err))};
    }

    for (auto& s : shelters_) {
        if (s.id == b.shelter_id) {
            if (!s.active) {
                json::Object err;
                err["error"] = "Selected shelter is currently closed";
                return {400, json::Value(std::move(err))};
            }
            if (s.available() < b.members) {
                json::Object err;
                err["error"] = "Insufficient available spaces in shelter";
                return {409, json::Value(std::move(err))};
            }
            // Automatic shelter availability update
            s.occupied += b.members;
            b.shelter_name = s.name;
            if (b.id.empty()) b.id = next_id("BK", bookings_.size());
            if (b.created_at.empty()) b.created_at = now_iso();
            b.status = "Confirmed";
            bookings_.insert(bookings_.begin(), b);
            save_locked();
            return {201, b.to_json()};
        }
    }

    json::Object err;
    err["error"] = "Shelter not found";
    return {404, json::Value(std::move(err))};
}

ApiResult DatabaseStore::cancel_booking(const std::string& id) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& b : bookings_) {
        if (b.id == id && b.status != "Cancelled") {
            b.status = "Cancelled";
            for (auto& s : shelters_) {
                if (s.id == b.shelter_id) {
                    s.occupied = std::max(0, s.occupied - b.members);
                    break;
                }
            }
            save_locked();
            return {200, b.to_json()};
        }
    }
    json::Object err;
    err["error"] = "Booking not found";
    return {404, json::Value(std::move(err))};
}

ApiResult DatabaseStore::list_resources(const std::string& shelter_id, const std::string& category) const {
    std::lock_guard<std::mutex> lock(mutex_);
    json::Array arr;
    for (const auto& r : resources_) {
        if (!shelter_id.empty() && r.shelter_id != shelter_id) continue;
        if (!category.empty() && category != "All" && to_lower(r.category) != to_lower(category)) continue;
        arr.push_back(r.to_json());
    }
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::create_resource(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    domain::ResourceItem r = domain::ResourceItem::from_json(payload);
    if (r.name.empty() || r.quantity < 0) {
        json::Object err;
        err["error"] = "Resource name and non-negative quantity are required";
        return {400, json::Value(std::move(err))};
    }
    if (r.id.empty()) r.id = next_id("RES", resources_.size());
    r.updated_at = now_iso();
    for (const auto& s : shelters_) {
        if (s.id == r.shelter_id) {
            r.shelter_name = s.name;
            break;
        }
    }
    resources_.push_back(r);
    save_locked();
    return {201, r.to_json()};
}

ApiResult DatabaseStore::update_resource(const std::string& id, const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& r : resources_) {
        if (r.id == id) {
            if (payload.get("quantity").is_number()) r.quantity = std::max(0, payload.get("quantity").as_int());
            if (!payload.get("name").as_string().empty()) r.name = payload.get("name").as_string();
            if (!payload.get("category").as_string().empty()) r.category = payload.get("category").as_string();
            r.updated_at = now_iso();
            save_locked();
            return {200, r.to_json()};
        }
    }
    json::Object err;
    err["error"] = "Resource not found";
    return {404, json::Value(std::move(err))};
}

ApiResult DatabaseStore::delete_resource(const std::string& id) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = std::remove_if(resources_.begin(), resources_.end(), [&](const auto& r) { return r.id == id; });
    if (it == resources_.end()) {
        json::Object err;
        err["error"] = "Resource not found";
        return {404, json::Value(std::move(err))};
    }
    resources_.erase(it, resources_.end());
    save_locked();
    json::Object ok;
    ok["deleted"] = id;
    return {200, json::Value(std::move(ok))};
}

ApiResult DatabaseStore::list_alerts(bool only_active) const {
    std::lock_guard<std::mutex> lock(mutex_);
    json::Array arr;
    for (const auto& a : alerts_) {
        if (only_active && !a.active) continue;
        arr.push_back(a.to_json());
    }
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::create_alert(const json::Value& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    domain::EmergencyAlert a = domain::EmergencyAlert::from_json(payload);
    if (a.title.empty() || a.message.empty()) {
        json::Object err;
        err["error"] = "Alert title and message are required";
        return {400, json::Value(std::move(err))};
    }
    if (a.id.empty()) a.id = next_id("ALT", alerts_.size());
    a.issued_at = now_iso();
    a.active = true;
    alerts_.insert(alerts_.begin(), a);
    save_locked();
    return {201, a.to_json()};
}

ApiResult DatabaseStore::delete_alert(const std::string& id) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = std::remove_if(alerts_.begin(), alerts_.end(), [&](const auto& a) { return a.id == id; });
    if (it == alerts_.end()) {
        json::Object err;
        err["error"] = "Alert not found";
        return {404, json::Value(std::move(err))};
    }
    alerts_.erase(it, alerts_.end());
    save_locked();
    json::Object ok;
    ok["deleted"] = id;
    return {200, json::Value(std::move(ok))};
}

ApiResult DatabaseStore::list_guidelines() const {
    json::Array arr;
    auto add_item = [&](const std::string& id, const std::string& title, const std::string& category, const std::vector<std::string>& steps) {
        json::Object obj;
        obj["id"] = id;
        obj["title"] = title;
        obj["category"] = category;
        json::Array s_arr;
        for (const auto& s : steps) s_arr.emplace_back(s);
        obj["steps"] = json::Value(std::move(s_arr));
        arr.emplace_back(std::move(obj));
    };
    add_item("GL-001", "Flood Evacuation Safety", "Flood", {
        "Move immediately to higher ground or an open CAPORA shelter.",
        "Avoid walking or driving through moving floodwater.",
        "Disconnect main electrical breakers before leaving home.",
        "Carry drinking water, medicines, and waterproof ID documents."
    });
    add_item("GL-002", "Earthquake Drop, Cover & Hold", "Earthquake", {
        "Drop onto your hands and knees to prevent falling.",
        "Cover your head and neck under a sturdy table or against an interior wall.",
        "Hold on until shaking stops completely before evacuating.",
        "Use stairs instead of elevators and watch for aftershocks."
    });
    add_item("GL-003", "Fire & Smoke Emergency", "Fire", {
        "Stay low under smoke where cleaner air remains.",
        "Check doors for heat with the back of your hand before opening.",
        "Use the nearest marked exit and assemble at the shelter muster point.",
        "Never re-enter a burning building for personal belongings."
    });
    add_item("GL-004", "Shelter Hygiene & Medical Care", "Health", {
        "Use boiled or bottled drinking water only.",
        "Report fever, dehydration, or injuries to shelter medical staff immediately.",
        "Sanitize hands before meals and after using shared facilities.",
        "Keep emergency prescriptions labeled and accessible."
    });
    return {200, json::Value(std::move(arr))};
}

ApiResult DatabaseStore::list_response_protocols() const {
    json::Array arr;
    auto add_phase = [&](const std::string& phase, const std::string& summary, const std::vector<std::string>& actions) {
        json::Object obj;
        obj["phase"] = phase;
        obj["summary"] = summary;
        json::Array a_arr;
        for (const auto& a : actions) a_arr.emplace_back(a);
        obj["actions"] = json::Value(std::move(a_arr));
        arr.emplace_back(std::move(obj));
    };
    add_phase("Before", "Preparedness & Early Readiness", {
        "Identify your nearest open CAPORA shelters and primary evacuation routes.",
        "Prepare a 72-hour emergency kit (water, dry rations, flashlight, first aid, power bank).",
        "Verify family emergency contacts and register dependents in CAPORA.",
        "Monitor official CAPORA advisory and warning alerts."
    });
    add_phase("During", "Active Incident Response", {
        "Follow evacuation orders immediately and check live shelter capacity in CAPORA.",
        "Reserve shelter space for your household to guarantee allocation.",
        "Keep emergency lines clear for critical rescue dispatches.",
        "Follow shelter coordinator instructions upon arrival."
    });
    add_phase("After", "Recovery & Safe Return", {
        "Wait for official clearance before returning to affected zones.",
        "Check structural, electrical, and water safety before re-entering buildings.",
        "Update your shelter check-out status so spaces reopen for others in need.",
        "Report damaged infrastructure or urgent supply shortages via CAPORA."
    });
    return {200, json::Value(std::move(arr))};
}

} // namespace capora::data
