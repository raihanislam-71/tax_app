import 'package:shared_preferences/shared_preferences.dart';

/// Persists auth tokens using SharedPreferences.
///
/// Call [init] once during app startup before reading tokens.
class TokenStorage {
  TokenStorage._();

  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';

  static SharedPreferences? _prefs;

  /// Must be called before any read / write.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Access token ──────────────────────────────────────
  static Future<void> saveAccessToken(String token) async {
    await _prefs?.setString(_accessKey, token);
  }

  static String? getAccessToken() => _prefs?.getString(_accessKey);

  // ── Refresh token ─────────────────────────────────────
  static Future<void> saveRefreshToken(String token) async {
    await _prefs?.setString(_refreshKey, token);
  }

  static String? getRefreshToken() => _prefs?.getString(_refreshKey);

  // ── Save both ─────────────────────────────────────────
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      saveAccessToken(accessToken),
      saveRefreshToken(refreshToken),
    ]);
  }

  // ── Clear (logout) ────────────────────────────────────
  static Future<void> clearTokens() async {
    await _prefs?.remove(_accessKey);
    await _prefs?.remove(_refreshKey);
  }

  /// `true` when both tokens exist.
  static bool get isLoggedIn =>
      getAccessToken() != null && getRefreshToken() != null;
}
