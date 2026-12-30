@echo off
setlocal enabledelayedexpansion
title CAPORA - Emergency Shelter Management Launcher

echo ==================================================
echo   CAPORA - Starting C++ Backend and Flutter App
echo ==================================================

cd /d "%~dp0"

if not exist "backend_cpp\capora_server.exe" (
    echo [1/3] Compiling CAPORA C++ Backend...
    where g++ >nul 2>nul
    if errorlevel 1 (
        echo ERROR: g++ not found in PATH. Install MinGW-w64 / MSYS2 UCRT64.
        pause
        exit /b 1
    )
    g++ -std=c++17 -O2 -Ibackend_cpp/include backend_cpp/src/data/database_store.cpp backend_cpp/src/presentation/http_server.cpp backend_cpp/src/main.cpp -lws2_32 -o backend_cpp/capora_server.exe
    if errorlevel 1 (
        echo ERROR: Failed to compile C++ backend.
        pause
        exit /b 1
    )
) else (
    echo [1/3] CAPORA C++ Backend binary found.
)

echo [2/3] Starting CAPORA C++ REST API on http://localhost:8080 ...
start "CAPORA C++ Backend" cmd /k "cd /d "%~dp0" && backend_cpp\capora_server.exe"

timeout /t 2 /nobreak >nul
start "" "http://localhost:8080/health"

echo [3/3] Launching Flutter application...
where flutter >nul 2>nul
if errorlevel 1 (
    if exist "C:\flutter\bin\flutter.bat" (
        set "PATH=C:\flutter\bin;%PATH%"
    )
)

where flutter >nul 2>nul
if errorlevel 1 (
    echo Flutter SDK not found in PATH. Backend is running at http://localhost:8080
    pause
    exit /b 0
)

flutter pub get
flutter run
pause
