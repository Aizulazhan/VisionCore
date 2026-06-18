import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'api_config.dart';

/// Service class dealing with local PHP API for authentication and user records.
class AuthService with ChangeNotifier {
  final bool isMockMode;

  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthService({this.isMockMode = false}) {
    debugPrint('AuthService initialized. Local Mock Mode: $isMockMode');
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Fetch user profile from the database.
  Future<void> fetchAndSetUser(String uid) async {
  try {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/get_user.php?uid=$uid'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'success') {
        final userMap = data['user'];

        _currentUser = UserModel.fromMap(
          userMap,
          userMap['uid'],
        );

        notifyListeners();
      }
    }
  } catch (e) {
    debugPrint('Fetch user error: $e');
  }
}

  /// Log in with Matric/Staff ID and password.
  Future<String?> signIn(String matricId, String password) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'matricId': matricId.trim(), 'password': password}),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          if (errorData.containsKey('message')) {
            return errorData['message'];
          }
        } catch (_) {}
        return 'Server returned error status ${response.statusCode}. Please verify that Apache is running and the backend is correctly configured.';
      }

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['status'] == 'success') {
        final userMap = responseData['user'] as Map<String, dynamic>;
        _currentUser = UserModel.fromMap(userMap, userMap['uid']);
        setLoading(false);
        notifyListeners();
        return null; // Return null on success
      } else {
        setLoading(false);
        return responseData['message'] ?? 'Failed to sign in.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: Could not decode response from ${ApiConfig.baseUrl}. Details: $e';
    }
  }

  /// Register a new user.
  Future<String?> signUp({
    required String name,
    required String matricId,
    required String email,
    required String programme,
    required String password,
    required String role,
  }) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/signup.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name.trim(),
          'matricId': matricId.trim().toUpperCase(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'programme': programme,
          'role': role,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          if (errorData.containsKey('message')) {
            return errorData['message'];
          }
        } catch (_) {}
        return 'Server returned error status ${response.statusCode}. Please verify that Apache is running and the backend is correctly configured.';
      }

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['status'] == 'success') {
        final userMap = responseData['user'] as Map<String, dynamic>;
        _currentUser = UserModel.fromMap(userMap, userMap['uid']);
        setLoading(false);
        notifyListeners();
        return null; // Return null on success
      } else {
        setLoading(false);
        return responseData['message'] ?? 'Failed to sign up.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: Could not decode response. Details: $e';
    }
  }

  /// Log out current user.
  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
  }

  /// Update user's name and programme.
  Future<String?> updateProfile(String name, String programme) async {
    if (_currentUser == null) return 'User not logged in.';
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/update_profile.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'uid': _currentUser!.uid,
          'name': name.trim(),
          'programme': programme.trim(),
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode}.';
      }

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['status'] == 'success') {
        final userMap = responseData['user'] as Map<String, dynamic>;
        _currentUser = UserModel.fromMap(userMap, userMap['uid']);
        setLoading(false);
        notifyListeners();
        return null;
      } else {
        setLoading(false);
        return responseData['message'] ?? 'Failed to update profile.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  /// Updates user password.
  Future<String?> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (_currentUser == null) return 'User not logged in.';
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/change_password.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'uid': _currentUser!.uid,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode}.';
      }

      final Map<String, dynamic> responseData = json.decode(response.body);

      setLoading(false);
      if (responseData['status'] == 'success') {
        return null;
      } else {
        return responseData['message'] ?? 'Failed to change password.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }
}
