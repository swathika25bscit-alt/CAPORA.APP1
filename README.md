# CAPORA — Emergency Shelter Management Application

CAPORA is a full-stack **Emergency Shelter Management System** built with a **Flutter** cross-platform mobile frontend and a **C++17** REST API backend following **Clean Architecture**.

## Features

- **Real-Time Dashboard**: Live overview of total shelter capacity, occupied/available spaces, active emergency alerts, and supply stock statistics.
- **Authentication & Profile Management**: Secure user registration, sign-in, sign-out, role-based access (`Coordinator`, `Responder`, `Citizen`), and profile editing with input validation.
- **Interactive Shelter Locator**: Pan/zoom shelter map with color-coded availability pins, GPS coordinates, directions, and status badges (`Open`, `Full`, `Closed`).
- **Search, Filter & Sort**: Filter shelters by district or open status, search by name/address, and sort by most available beds, lowest occupancy, or name.
- **Automatic Capacity Updates**: Shelter occupancy and availability automatically recalculate whenever evacuee bookings are created or cancelled.
- **Resource Management**: Track Drinking Water, Food, Medicines, and Emergency Supplies with low-stock warnings and live quantity adjustments.
- **Emergency Alert System**: Severity-coded (`Critical`, `Warning`, `Advisory`) incident notifications and coordinator broadcasts.
- **Safety Guidelines & Response Module**: Step-by-step disaster safety instructions and organized **Before / During / After** emergency response checklists.
- **Coordinator Admin Panel**: Manage shelters, live occupancy/capacity, emergency announcements, and registered users.
- **Offline-Friendly & Auto-Retry**: Connection status indicator (`Online` / `Offline`), cached data fallback, configurable backend URL (Wi-Fi / LAN / mobile data / localhost), and automatic background reconnection.

## Architecture

```text
Source-Code/
├── lib/                          # Flutter Clean Architecture Frontend
│   ├── core/                     # Constants, ApiClient, Theme, Validators
│   └── features/
│       ├── auth/                 # Login, Register, Logout, Profile
│       ├── shelter/              # Dashboard, Shelters, Locator Map, Details
│       ├── booking/              # Evacuee Allocation & Bookings
│       ├── resources/            # Food, Water, Medicine & Supply Tracking
│       ├── alerts/               # Emergency Alerts & Broadcasts
│       ├── safety/               # Safety Guidelines & Before/During/After
│       └── admin/                # Coordinator Admin Panel
├── backend_cpp/                  # C++17 Clean Architecture REST API
│   ├── include/capora/
│   │   ├── json.hpp              # Lightweight JSON parser & serializer
│   │   ├── domain/entities.hpp   # Domain models
│   │   ├── data/database_store.hpp
│   │   └── presentation/http_server.hpp
│   ├── src/
│   │   ├── data/database_store.cpp
│   │   ├── presentation/http_server.cpp
│   │   └── main.cpp
│   └── tests/test_backend.cpp    # C++ unit tests
├── assets/                       # App configuration assets
├── test/                         # Flutter unit & widget tests
├── run_localhost.bat             # One-click Windows launcher
└── pubspec.yaml
```

## Quick Start (Windows)

### 1. One-Click Launch
Double-click `run_localhost.bat` inside `Source-Code/`. It compiles the C++ backend (if needed), starts the REST API on `http://localhost:8080`, and launches the Flutter app.

### 2. Manual C++ Backend Build & Test
```powershell
cd Source-Code
g++ -std=c++17 -O2 -Ibackend_cpp/include backend_cpp/src/data/database_store.cpp backend_cpp/tests/test_backend.cpp -o backend_cpp/test_backend.exe
.\backend_cpp\test_backend.exe
g++ -std=c++17 -O2 -Ibackend_cpp/include backend_cpp/src/data/database_store.cpp backend_cpp/src/presentation/http_server.cpp backend_cpp/src/main.cpp -lws2_32 -o backend_cpp/capora_server.exe
.\backend_cpp\capora_server.exe
```

### 3. Flutter Run & Release APK Build
```powershell
cd Source-Code
flutter pub get
flutter test
flutter build apk --release
```

## Demo Credentials
- **Coordinator (Admin)**: `admin@capora.org` / `Admin@123`
- **Field Responder**: `responder@capora.org` / `Rescue@123`
