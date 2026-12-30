#pragma once

#include <string>
#include <vector>
#include "capora/json.hpp"

namespace capora::domain {

struct User {
    std::string id;
    std::string name;
    std::string email;
    std::string password_hash;
    std::string role;   // "Coordinator" or "Responder" or "Citizen"
    std::string phone;
    bool active = true;

    json::Value to_public_json() const {
        json::Object obj;
        obj["id"] = id;
        obj["name"] = name;
        obj["email"] = email;
        obj["role"] = role;
        obj["phone"] = phone;
        obj["active"] = active;
        return json::Value(std::move(obj));
    }

    json::Value to_storage_json() const {
        auto v = to_public_json();
        v["passwordHash"] = password_hash;
        return v;
    }

    static User from_json(const json::Value& v) {
        User u;
        u.id = v.get("id").as_string();
        u.name = v.get("name").as_string();
        u.email = v.get("email").as_string();
        u.password_hash = v.get("passwordHash").as_string();
        u.role = v.get("role").as_string("Responder");
        u.phone = v.get("phone").as_string();
        u.active = v.get("active").as_bool(true);
        return u;
    }
};

struct Shelter {
    std::string id;
    std::string name;
    std::string address;
    std::string district;
    int capacity = 0;
    int occupied = 0;
    double latitude = 0.0;
    double longitude = 0.0;
    bool active = true;
    std::vector<std::string> resources;
    std::string contact_phone;

    int available() const {
        return capacity > occupied ? (capacity - occupied) : 0;
    }

    std::string status() const {
        if (!active) return "Closed";
        if (available() == 0) return "Full";
        return "Open";
    }

    json::Value to_json() const {
        json::Object obj;
        obj["id"] = id;
        obj["name"] = name;
        obj["address"] = address;
        obj["district"] = district;
        obj["capacity"] = capacity;
        obj["occupied"] = occupied;
        obj["available"] = available();
        obj["status"] = status();
        obj["latitude"] = latitude;
        obj["longitude"] = longitude;
        obj["active"] = active;
        obj["contactPhone"] = contact_phone;
        json::Array res_arr;
        for (const auto& r : resources) res_arr.emplace_back(r);
        obj["resources"] = json::Value(std::move(res_arr));
        return json::Value(std::move(obj));
    }

    static Shelter from_json(const json::Value& v) {
        Shelter s;
        s.id = v.get("id").as_string();
        s.name = v.get("name").as_string();
        s.address = v.get("address").as_string();
        s.district = v.get("district").as_string();
        s.capacity = v.get("capacity").as_int();
        s.occupied = v.get("occupied").as_int();
        s.latitude = v.get("latitude").as_double();
        s.longitude = v.get("longitude").as_double();
        s.active = v.get("active").as_bool(true);
        s.contact_phone = v.get("contactPhone").as_string();
        for (const auto& r : v.get("resources").as_array()) {
            s.resources.push_back(r.as_string());
        }
        return s;
    }
};

struct Booking {
    std::string id;
    std::string shelter_id;
    std::string shelter_name;
    std::string resident_name;
    int members = 1;
    std::string contact;
    std::string status = "Confirmed";
    std::string created_at;

    json::Value to_json() const {
        json::Object obj;
        obj["id"] = id;
        obj["shelterId"] = shelter_id;
        obj["shelterName"] = shelter_name;
        obj["residentName"] = resident_name;
        obj["members"] = members;
        obj["contact"] = contact;
        obj["status"] = status;
        obj["createdAt"] = created_at;
        return json::Value(std::move(obj));
    }

    static Booking from_json(const json::Value& v) {
        Booking b;
        b.id = v.get("id").as_string();
        b.shelter_id = v.get("shelterId").as_string();
        b.shelter_name = v.get("shelterName").as_string();
        b.resident_name = v.get("residentName").as_string();
        b.members = v.get("members").as_int(1);
        b.contact = v.get("contact").as_string();
        b.status = v.get("status").as_string("Confirmed");
        b.created_at = v.get("createdAt").as_string();
        return b;
    }
};

struct ResourceItem {
    std::string id;
    std::string shelter_id;
    std::string shelter_name;
    std::string category; // "Food", "Water", "Medicine", "Supplies"
    std::string name;
    int quantity = 0;
    std::string unit;
    int min_threshold = 20;
    std::string updated_at;

    std::string stock_status() const {
        if (quantity <= 0) return "Out of Stock";
        if (quantity <= min_threshold) return "Low";
        return "Adequate";
    }

    json::Value to_json() const {
        json::Object obj;
        obj["id"] = id;
        obj["shelterId"] = shelter_id;
        obj["shelterName"] = shelter_name;
        obj["category"] = category;
        obj["name"] = name;
        obj["quantity"] = quantity;
        obj["unit"] = unit;
        obj["minThreshold"] = min_threshold;
        obj["stockStatus"] = stock_status();
        obj["updatedAt"] = updated_at;
        return json::Value(std::move(obj));
    }

    static ResourceItem from_json(const json::Value& v) {
        ResourceItem r;
        r.id = v.get("id").as_string();
        r.shelter_id = v.get("shelterId").as_string();
        r.shelter_name = v.get("shelterName").as_string();
        r.category = v.get("category").as_string("Supplies");
        r.name = v.get("name").as_string();
        r.quantity = v.get("quantity").as_int();
        r.unit = v.get("unit").as_string("units");
        r.min_threshold = v.get("minThreshold").as_int(20);
        r.updated_at = v.get("updatedAt").as_string();
        return r;
    }
};

struct EmergencyAlert {
    std::string id;
    std::string title;
    std::string message;
    std::string severity; // "Critical", "Warning", "Advisory"
    std::string district;
    std::string issued_at;
    bool active = true;

    json::Value to_json() const {
        json::Object obj;
        obj["id"] = id;
        obj["title"] = title;
        obj["message"] = message;
        obj["severity"] = severity;
        obj["district"] = district;
        obj["issuedAt"] = issued_at;
        obj["active"] = active;
        return json::Value(std::move(obj));
    }

    static EmergencyAlert from_json(const json::Value& v) {
        EmergencyAlert a;
        a.id = v.get("id").as_string();
        a.title = v.get("title").as_string();
        a.message = v.get("message").as_string();
        a.severity = v.get("severity").as_string("Warning");
        a.district = v.get("district").as_string("All Districts");
        a.issued_at = v.get("issuedAt").as_string();
        a.active = v.get("active").as_bool(true);
        return a;
    }
};

} // namespace capora::domain
