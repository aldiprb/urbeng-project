import '../models/auth_response.dart';

// Catatan: Kedua import di bawah ini akan menghasilkan error merah (sementara)
// karena kita belum membuat file api_client.dart dan api_endpoints.dart.
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';

class AuthRepository {
  final ApiClient _apiClient;

  /// Dependency Injection: ApiClient disuntikkan ke dalam repository
  /// agar lebih mudah untuk di-test (mocking) nantinya.
  AuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Fungsi untuk melakukan Login
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      // Mengirim POST request ke endpoint login CI4
      final response = await _apiClient.post(
        ApiEndpoints.login,
        body: {
          'email': email,
          'password': password,
        },
      );

      // Mem-parsing map JSON menjadi object AuthResponse
      return AuthResponse.fromJson(response);
    } catch (e) {
      // Melempar error ke layer presentasi (UI) agar bisa ditampilkan di SnackBar
      throw Exception('Gagal melakukan login: $e');
    }
  }

  /// Fungsi untuk melakukan Registrasi Akun Baru
  Future<AuthResponse> register({
    required String nama,
    required String email,
    required String password,
    String? noTelepon,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'nama': nama,
        'email': email,
        'password': password,
      };

      // Hanya masukkan no_telepon jika user mengisinya
      if (noTelepon != null && noTelepon.isNotEmpty) {
        requestBody['no_telepon'] = noTelepon;
      }

      // Mengirim POST request ke endpoint register CI4
      final response = await _apiClient.post(
        ApiEndpoints.register,
        body: requestBody,
      );

      return AuthResponse.fromJson(response);
    } catch (e) {
      throw Exception('Gagal mendaftar: $e');
    }
  }
}