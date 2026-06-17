import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';

class NotificationService extends ChangeNotifier {
  static const String _storageKey = 'visioncore_notifications';
  final List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  NotificationService() {
    _loadNotifications();
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    _saveNotifications();
    notifyListeners();
  }

  void addNotifications(List<NotificationModel> notifications) {
    _notifications.insertAll(0, notifications);
    _saveNotifications();
    notifyListeners();
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index >= 0) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _saveNotifications();
      notifyListeners();
    }
  }

  void markAllAsRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      _saveNotifications();
      notifyListeners();
    }
  }

  void clear() {
    _notifications.clear();
    _saveNotifications();
    notifyListeners();
  }

  void logNotification(String title, String body, {String type = 'info'}) {
    addNotification(
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        isRead: false,
      ),
    );
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) return;

    final rawList = jsonDecode(jsonString) as List<dynamic>;
    final loaded = rawList
        .cast<Map<String, dynamic>>()
        .map((map) => NotificationModel.fromMap(map, id: map['id']?.toString()))
        .toList();

    _notifications
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(
      _notifications.map((n) => n.toMap()).toList(),
    );
    await prefs.setString(_storageKey, jsonString);
  }
}
