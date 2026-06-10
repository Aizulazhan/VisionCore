# VisionCore - Local MySQL & PHP API Setup Guide

This directory contains the PHP API backend that replaces Firebase. Follow these steps to set up the backend on your localhost using XAMPP, WampServer, or any Apache/MySQL environment.

## 1. Setup Local Apache & MySQL Server
1. Download and install **XAMPP** (or WampServer/MAMP).
2. Start the **Apache** and **MySQL** services from the control panel.

## 2. Import Database in phpMyAdmin
1. Open your browser and navigate to the phpMyAdmin panel: `http://localhost/phpmyadmin/`.
2. Click on the **Databases** tab.
3. Create a new database named `visioncore_db` (using Collation `utf8mb4_unicode_ci`).
4. Click on the newly created `visioncore_db` in the sidebar.
5. Click on the **Import** tab at the top.
6. Choose the `visioncore.sql` file located in the root of the project.
7. Click **Import** (or **Go** depending on your phpMyAdmin version).

## 3. Place PHP Files in Web Root
1. Locate the Apache web root directory:
   - For XAMPP: `C:\xampp\htdocs\`
   - For WampServer: `C:\wamp64\www\`
2. Create a folder named `visioncore` inside the web root.
3. Copy all files from this `backend` folder (including `db.php`, `login.php`, `signup.php`, etc.) into that newly created `visioncore` directory.
4. Verify by opening `http://localhost/visioncore/get_subjects.php` in your browser. You should see a JSON output with the subjects list.

## 4. Run the Flutter App
- If running on the **Android Emulator**, it connects to `http://10.0.2.2/visioncore` (localhost address inside emulator).
- If running on **iOS Simulator / Windows / Web / Mac / Linux**, it connects to `http://localhost/visioncore`.
- You can configure or change the base URL in `lib/services/api_config.dart`.
