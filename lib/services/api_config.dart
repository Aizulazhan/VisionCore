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
        return 'http://$computerIp/$folderName';
      }
    } catch (_) {}

    return 'http://localhost/$folderName';
  }
}
