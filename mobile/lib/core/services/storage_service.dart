import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  StorageService({
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userJsonKey = 'user_json';
  static const String _userRoleKey = 'user_role';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _lastLatitudeKey = 'last_latitude';
  static const String _lastLongitudeKey = 'last_longitude';

  final FlutterSecureStorage _secureStorage;
  SharedPreferences? _preferences;

  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    String? userJson,
    String? userRole,
  }) async {
    await saveAccessToken(accessToken);

    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await saveRefreshToken(refreshToken);
    }

    if (userJson != null && userJson.trim().isNotEmpty) {
      await saveUserJson(userJson);
    }

    if (userRole != null && userRole.trim().isNotEmpty) {
      await saveUserRole(userRole);
    }

    await setLoggedIn(true);
  }

  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(
      key: _accessTokenKey,
      value: token.trim(),
    );
  }

  Future<String?> getAccessToken() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token;
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(
      key: _refreshTokenKey,
      value: token.trim(),
    );
  }

  Future<String?> getRefreshToken() async {
    final token = await _secureStorage.read(key: _refreshTokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token;
  }

  Future<void> saveUserJson(String userJson) async {
    final preferences = await _prefs;
    await preferences.setString(_userJsonKey, userJson);
  }

  Future<String?> getUserJson() async {
    final preferences = await _prefs;
    final userJson = preferences.getString(_userJsonKey);

    if (userJson == null || userJson.trim().isEmpty) {
      return null;
    }

    return userJson;
  }

  Future<void> saveUserRole(String role) async {
    final preferences = await _prefs;
    await preferences.setString(_userRoleKey, role.trim());
  }

  Future<String?> getUserRole() async {
    final preferences = await _prefs;
    final role = preferences.getString(_userRoleKey);

    if (role == null || role.trim().isEmpty) {
      return null;
    }

    return role;
  }

  Future<void> setLoggedIn(bool value) async {
    final preferences = await _prefs;
    await preferences.setBool(_isLoggedInKey, value);
  }

  Future<bool> isLoggedIn() async {
    final preferences = await _prefs;
    return preferences.getBool(_isLoggedInKey) ?? false;
  }

  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null;
  }

  Future<void> saveLastKnownLocation({
    required double latitude,
    required double longitude,
  }) async {
    final preferences = await _prefs;
    await preferences.setDouble(_lastLatitudeKey, latitude);
    await preferences.setDouble(_lastLongitudeKey, longitude);
  }

  Future<StoredLocation?> getLastKnownLocation() async {
    final preferences = await _prefs;
    final latitude = preferences.getDouble(_lastLatitudeKey);
    final longitude = preferences.getDouble(_lastLongitudeKey);

    if (latitude == null || longitude == null) {
      return null;
    }

    return StoredLocation(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> clearLastKnownLocation() async {
    final preferences = await _prefs;
    await preferences.remove(_lastLatitudeKey);
    await preferences.remove(_lastLongitudeKey);
  }

  Future<void> clearSession() async {
    final preferences = await _prefs;

    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);

    await preferences.remove(_userJsonKey);
    await preferences.remove(_userRoleKey);
    await preferences.remove(_isLoggedInKey);
  }

  Future<void> clearAll() async {
    final preferences = await _prefs;

    await _secureStorage.deleteAll();
    await preferences.clear();
  }

  Future<SharedPreferences> get _prefs async {
    _preferences ??= await SharedPreferences.getInstance();
    return _preferences!;
  }
}

class StoredLocation {
  const StoredLocation({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}
