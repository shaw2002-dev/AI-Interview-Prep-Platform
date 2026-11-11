
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  TokenStorage._();

  static const String _tokenKey = 'access_token';
  static const String _lastActiveKey = 'last_active_timestamp';

  // SAVE JWT TOKEN
  static Future<void> saveToken(String token) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_tokenKey, token);
    await updateLastActive();
  }

  // RETRIEVE JWT TOKEN
  static Future<String?> getToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_tokenKey);
  }

  // UPDATE LAST ACTIVE TIME
  static Future<void> updateLastActive() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setInt(
      _lastActiveKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // GET LAST ACTIVE TIME
  static Future<DateTime?> getLastActive() async {
    final preferences = await SharedPreferences.getInstance();

    final timestamp = preferences.getInt(_lastActiveKey);

    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // CHECK WHETHER SESSION HAS EXPIRED
  static Future<bool> isSessionExpired() async {
    final lastActive = await getLastActive();

    // Existing users without a saved timestamp get a fresh starting point.
    if (lastActive == null) {
      await updateLastActive();
      return false;
    }

    final difference = DateTime.now().difference(lastActive);

    return difference >= const Duration(hours: 48);
  }

  // LOGOUT
  static Future<void> removeToken() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_tokenKey);
    await preferences.remove(_lastActiveKey);
  }

  // CHECK WHETHER USER IS LOGGED IN
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
