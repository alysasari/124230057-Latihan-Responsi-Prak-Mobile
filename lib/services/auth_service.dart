import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Box get _box => Hive.box('users');

  static Future<bool> register(String username, String email, String password) async {
    final key = email.toLowerCase();
    if (_box.containsKey(key)) return false;
    final user = {'username': username, 'email': email, 'password': password};
    await _box.put(key, user);
    return true;
  }

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final key = email.toLowerCase();
    if (!_box.containsKey(key)) return null;
    final user = Map<String, dynamic>.from(_box.get(key) as Map);
    if (user['password'] == password) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('loggedIn', true);
      await prefs.setString('userEmail', user['email']);
      await prefs.setString('userName', user['username']);
      return user;
    }
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<Map<String, dynamic>?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail');
    if (email == null) return null;
    final key = email.toLowerCase();
    if (!_box.containsKey(key)) return null;
    final user = Map<String, dynamic>.from(_box.get(key) as Map);
    return user;
  }
}
