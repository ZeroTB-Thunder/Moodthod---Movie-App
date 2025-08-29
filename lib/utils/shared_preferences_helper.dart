// File: lib/utils/shared_preferences_helper.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:demo1/data/models/user.dart';

class SharedPreferencesHelper {
  static const String _userKey = 'currentUser';
  static const String _userEmailKey = 'currentUserEmail'; // Thêm key mới để lưu email

  // Phương thức lưu toàn bộ đối tượng User (không thay đổi)
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final String userData = jsonEncode(user.toMap());
    await prefs.setString(_userKey, userData);
  }

  // Phương thức lấy toàn bộ đối tượng User (không thay đổi)
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userData = prefs.getString(_userKey);
    if (userData != null) {
      final Map<String, dynamic> userMap = jsonDecode(userData);
      return User.fromMap(userMap);
    }
    return null;
  }

  // Thêm phương thức mới để lưu email
  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEmailKey, email);
  }

  // Thêm phương thức mới để lấy email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  // Sửa phương thức removeUser để xóa cả hai key
  static Future<void> removeUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_userEmailKey);
  }
}