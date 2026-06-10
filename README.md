# VisionCore — UMPSA Student Academic Management System

A Flutter application that serves as a student academic portal for Universiti Malaysia Pahang Al-Sultan Abdullah (UMPSA). It connects to a local XAMPP/MySQL backend via PHP REST APIs.

## Features

- **Student Portal**: Subject registration, tuition fees, credit claiming, profile management
- **Registrar Dashboard**: Add/remove subjects, toggle subject availability
- **Pusat Adab Dashboard**: Manage student conduct status
- **Treasury Dashboard**: Manage student fee payment status

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| Backend | PHP (Apache via XAMPP) |
| Database | MySQL (via phpMyAdmin) |
| State | Provider |
| Fonts | Google Fonts (Inter, Outfit) |

## Setup

### 1. Prerequisites
- [XAMPP](https://www.apachefriends.org/) with Apache and MySQL running
- [Flutter SDK](https://flutter.dev/docs/get-started/install)

### 2. Database
1. Open `http://localhost/phpmyadmin`
2. Import `visioncore.sql` to create `visioncore_db`

### 3. Backend
The PHP backend files are in the `backend/` folder and are served directly at:
```
http://localhost/VisionCore/backend/
```
> **Note:** The project must be placed at `C:\xampp\htdocs\VisionCore` for the URLs to work correctly.

### 4. Run the App
```bash
flutter pub get
flutter run
```

## Platform Support

| Platform | Status |
|----------|--------|
| Windows | ✅ Supported |
| Android (Emulator) | ✅ Supported (`10.0.2.2` auto-routing) |
| Android (Physical) | ✅ Replace `localhost` with your machine's local IP in `api_config.dart` |
| Web | ✅ Supported |
| iOS | ✅ Supported |
| Linux / macOS | ✅ Supported |

## API Configuration

The base URL is managed in [`lib/services/api_config.dart`](lib/services/api_config.dart):
- Android Emulator → `http://10.0.2.2/VisionCore/backend`
- All other platforms → `http://localhost/VisionCore/backend`
- Physical device → Change to your machine's local IP address
