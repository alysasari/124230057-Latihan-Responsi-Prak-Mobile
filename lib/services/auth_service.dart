import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Box get _box => Hive.box('users');

  // REGISTER → fullname, username, email, password
  static Future<bool> register(
      String fullname, String username, String email, String password) async {
    
    final key = username.toLowerCase();

    // Username tidak boleh duplikat
    if (_box.containsKey(key)) return false;

    final user = {
      'fullname': fullname,
      'username': username,
      'email': email,
      'password': password,
    };

    await _box.put(key, user);
    return true;
  }

  // LOGIN → username + password
  static Future<Map<String, dynamic>?> login(
      String username, String password) async {
    
    final key = username.toLowerCase();

    if (!_box.containsKey(key)) return null;

    final user = Map<String, dynamic>.from(_box.get(key));

    if (user['password'] == password) {
      final prefs = await SharedPreferences.getInstance();

      // SIMPAN SESSION
      await prefs.setBool('loggedIn', true);
      await prefs.setString('currentUser', user['username']);

      return user;
    }

    return null;
  }

  // LOGOUT → hapus session
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // GET CURRENT USER → ambil username dari SharedPreferences
  static Future<Map<String, dynamic>?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('currentUser');

    if (username == null) return null;

    final key = username.toLowerCase();
    if (!_box.containsKey(key)) return null;

    return Map<String, dynamic>.from(_box.get(key));
  }
}
