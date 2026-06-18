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
    const String ip = '10.115.41.6'; // IP komputer anda (semak balik)
    const String folder = 'VisionCore/backend';

    if (kIsWeb) return 'http://localhost/$folder';

    try {
      if (Platform.isAndroid) return 'http://$ip/$folder';
    } catch (_) {}

    return 'http://localhost/$folder';
  }
}


