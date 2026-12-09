import 'package:flutter/foundation.dart';

import '../data/taskly_repository.dart';
import '../models/models.dart';
import 'load_status.dart';

/// Who is logged in, which language, which mode (customer/worker),
/// and their notifications.
class SessionController extends ChangeNotifier {
  SessionController(this._repo);
  final TasklyRepository _repo;

  LoadStatus status = LoadStatus.idle;
  String? error;
  UserProfile? profile;
  List<AppNotification> notifications = [];
  UserRole mode = UserRole.customer;
  String _lang = 'en';

  bool get isUr => _lang == 'ur';
  String get languageCode => _lang;
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final p = await _repo.fetchProfile();
      final n = await _repo.fetchNotifications();
      profile = p;
      notifications = n;
      mode = p.role;
      _lang = p.preferredLanguage;
      status = LoadStatus.ready;
    } catch (e) {
      error = e.toString();
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code == _lang) return;
    _lang = code;
    notifyListeners();
    try {
      await _repo.updatePreferredLanguage(code);
    } catch (_) {
      // Not critical: the language still changed on screen.
    }
  }

  void setMode(UserRole newMode) {
    mode = newMode;
    notifyListeners();
  }

  Future<void> markAllRead() async {
    if (unreadCount == 0) return;
    notifications = notifications.map((n) => n.asRead()).toList();
    notifyListeners();
    try {
      await _repo.markNotificationsRead();
    } catch (_) {}
  }
}
