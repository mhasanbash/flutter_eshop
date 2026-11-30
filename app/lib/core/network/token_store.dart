import 'package:shared_preferences/shared_preferences.dart';

const String _accessTokenKey = 'accessToken';
const String _refreshTokenKey = 'refreshToken';

/// Reads the stored JWT access token, or `null` when none is available.
Future<String?> getAccessToken() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  } catch (_) {
    return null;
  }
}

Future<void> saveAccessToken(String token) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, token);
  } catch (_) {
    // A failed write only means the session is lost on the next launch.
  }
}

/// Reads the stored JWT refresh token, or `null` when none is available.
Future<String?> getRefreshToken() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  } catch (_) {
    return null;
  }
}

Future<void> saveRefreshToken(String token) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, token);
  } catch (_) {
    // A failed write only means the session is lost on the next launch.
  }
}
