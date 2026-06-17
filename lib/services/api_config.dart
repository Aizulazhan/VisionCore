import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Base URL of your local PHP server.
  /// - Under Android emulator, 10.0.2.2 points to host machine's localhost.
  /// - Under Web, iOS, Windows, or macOS, localhost points to the host.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost/VisionCore/backend';
    }
    
    try {
      if (Platform.isAndroid) {
        return 'http://10.115.41.6/VisionCore/backend';
      }
    } catch (_) {
      // Platform check can throw on some platforms (like web compilation mismatch)
    }
    
    return 'http://localhost/VisionCore/backend';
  }
}


