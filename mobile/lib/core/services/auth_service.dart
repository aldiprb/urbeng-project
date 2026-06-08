import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_endpoints.dart';
import '../network/api_client.dart';
import 'storage_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final storageService = ref.watch(storageServiceProvider);

  return AuthService(
    apiClient: apiClient,
    storageService: storageService,
  );
});

class AuthService {
  AuthService({
    required ApiClient apiClient,
    required StorageService storageService,
  })  : _apiClient = apiClient,
        _storageService = storageService;

  final ApiClient _apiClient;
  final StorageService _storageService;

  // ---------------------------------------------------------------------------
  // LOGIN (CI4 ONLY)
  // ---------------------------------------------------------------------------
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        body: {
          'email': email.trim(),
          'password': password,
        },
      );

      final session = AuthSession.fromApiResponse(response);

      await _persistSession(session);
      return session;
    } catch (e) {
      throw const ApiException(message: 'Email atau password salah.');
    }
  }

  // ---------------------------------------------------------------------------
  // REGISTER (CI4 ONLY)
  // ---------------------------------------------------------------------------
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    String? phoneNumber,
  }) async {
    if (password != confirmPassword) {
      throw const ApiException(
          message: 'Password dan Konfirmasi Password tidak cocok.');
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.register,
        body: {
          'nama': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'no_telepon': phoneNumber?.trim(),
        }..removeWhere(
            (key, value) => value == null || '$value'.trim().isEmpty),
      );

      final session = AuthSession.fromApiResponse(response);
      await _persistSession(session);

      return session;
    } catch (e) {
      throw const ApiException(message: 'Gagal melakukan pendaftaran.');
    }
  }

  // ---------------------------------------------------------------------------
  // LOGOUT
  // ---------------------------------------------------------------------------
  Future<void> logout() async {
    await _storageService.clearSession();
  }

  // ---------------------------------------------------------------------------
  // SESSION
  // ---------------------------------------------------------------------------
  Future<AuthSession?> restoreSession({
    bool refreshProfile = false,
  }) async {
    final accessToken = await _storageService.getAccessToken();
    if (accessToken == null) return null;

    AuthUser? user = await getStoredUser();

    if (refreshProfile) {
      try {
        user = await fetchProfile();
      } catch (e) {
        await logout();
        return null;
      }
    }

    return AuthSession(
      accessToken: accessToken,
      user: user,
    );
  }

  Future<AuthUser?> getStoredUser() async {
    final rawUser = await _storageService.getUserJson();
    if (rawUser == null) return null;

    try {
      final decoded = jsonDecode(rawUser);
      return AuthUser.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<AuthUser?> fetchProfile() async {
    final response = await _apiClient.get('/auth/profile');

    final user = AuthUser.fromApiResponse(response);
    if (user == null) return null;

    await _storageService.saveUserJson(jsonEncode(user.toJson()));

    if (user.role != null) {
      await _storageService.saveUserRole(user.role!);
    }

    return user;
  }

  Future<bool> isAuthenticated() async {
    return _storageService.hasAccessToken();
  }

  Future<void> _persistSession(AuthSession session) async {
    final accessToken = session.accessToken;
    if (accessToken == null) return;

    await _storageService.saveSession(
      accessToken: accessToken,
      userJson:
          session.user != null ? jsonEncode(session.user!.toJson()) : null,
      userRole: session.user?.role,
    );
  }
}

// =============================================================================
// MODEL
// =============================================================================

class AuthSession {
  const AuthSession({
    required this.accessToken,
    this.user,
    this.message,
  });

  final String? accessToken;
  final AuthUser? user;
  final String? message;

  factory AuthSession.fromApiResponse(dynamic responseData) {
    return AuthSession(
      accessToken: responseData['token'],
      user: AuthUser.fromApiResponse(responseData),
      message: responseData['message'],
    );
  }
}

class AuthUser {
  const AuthUser({
    this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.role,
  });

  final int? id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? role;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'],
      name: json['nama'] ?? json['name'] ?? '-',
      email: json['email'] ?? '-',
      phoneNumber: json['no_telepon'],
      role: json['role'],
    );
  }

  static AuthUser? fromApiResponse(dynamic data) {
    if (data == null) return null;

    final user = data['user'] ?? data['data'];
    if (user == null) return null;

    return AuthUser.fromJson(user);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'email': email,
      'no_telepon': phoneNumber,
      'role': role,
    };
  }
}

class ApiException implements Exception {
  final String message;
  const ApiException({required this.message});

  @override
  String toString() => message;
}