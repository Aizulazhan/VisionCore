import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Base URL of your local PHP server.
  ///
  /// IMPORTANT:
  /// - Use '10.0.2.2' for Android Emulator.
  /// - Use your COMPUTER'S IP (e.g., 192.168.x.x) for Physical Devices.
  /// - Ensure the path matches your folder in htdocs (e.g., /visioncore).
  static String get baseUrl {
    // CHANGE THIS TO YOUR COMPUTER'S IP IF USING A PHYSICAL DEVICE
    const String computerIp = '10.62.68.117';
    const String folderName =
        'visioncore/backend'; // Matches README instructions

    if (kIsWeb) {
      return 'http://localhost/$folderName';
    }

    try {
      if (Platform.isAndroid) {
<<<<<<< HEAD
        return 'http://10.115.41.6/VisionCore/backend';
=======
        return 'http://$computerIp/$folderName';
>>>>>>> 56e080852e745ae8004b808672bd42654703fae1
      }
    } catch (_) {}

    return 'http://localhost/$folderName';
  }
}


