import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../models/user.dart';

class UserService {
  static String userName = 'Joshua Carlo Braza';
  static User? currentUser;

  static bool get isLoggedIn => currentUser != null;

  static Future<User> login(String username, String password) async {
    if (username == 'Joshua' && password == 'Joshua123') {
      final user = const User(
        id: '1', // using 1 so posts from user 1 (Joshua) will load in profile screen as fallback, or use a custom ID. Let's stick to '1' for dummy json posts.
        name: 'Joshua Carlo Braza',
        username: 'Joshua',
        email: 'joshua@example.com',
        profileImage: 'assets/icons/Joshua.jpg',
      );
      await _saveSession(user);
      _setCurrentUser(user);
      return user;
    }

    final response = await http.post(
      Uri.parse('$host/user/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Unable to sign in');
    }

    final user = User.fromJson(jsonDecode(response.body));
    await _saveSession(user);
    _setCurrentUser(user);
    return user;
  }

  static Future<bool> restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    final storedUser = preferences.getString('current_user');
    if (storedUser == null) return false;

    _setCurrentUser(User.fromJson(jsonDecode(storedUser)));
    return true;
  }

  static Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('current_user');
    currentUser = null;
    userName = 'Joshua Carlo Braza';
  }

  static Future<void> _saveSession(User user) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('current_user', jsonEncode(user.toJson()));
  }

  static void _setCurrentUser(User user) {
    currentUser = user;
    userName = user.name.isNotEmpty ? user.name : user.username;
  }

  static void setUserName(String name) {
    userName = name.trim();
  }

  static String displayName() {
    if (currentUser != null && currentUser!.name.isNotEmpty) {
      return currentUser!.name;
    }
    if (userName.contains('@')) {
      return userName.split('@')[0];
    }
    return userName.isNotEmpty ? userName : 'Joshua Carlo Braza';
  }

  User _currentUser = const User(
    id: 'joshua-carlo-braza',
    name: 'Joshua Carlo Braza',
    username: 'joshua',
  );

  User get user => _currentUser;

  void updateUserName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    _currentUser = User(
      id: _currentUser.id,
      name: trimmedName,
      username: _currentUser.username,
      profileImage: _currentUser.profileImage,
    );
  }
}
