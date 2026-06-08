import 'package:flutter/foundation.dart';

class ApiEndpoints {
  /// Base URL untuk server CodeIgniter 4.
  ///
  /// Flutter Web / Chrome:
  /// - gunakan localhost / 127.0.0.1
  ///
  /// Android Emulator:
  /// - gunakan 10.0.2.2
  ///
  /// HP fisik:
  /// - gunakan IP laptop, contoh: http://192.168.1.5:8080/api
  ///
  /// Production:
  /// - gunakan domain hosting, contoh: https://urbeng-api.com/api
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }

    return 'http://10.0.2.2:8080/api';
  }

  // ==========================================
  // AUTHENTICATION ENDPOINTS
  // ==========================================
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // ==========================================
  // BENGKEL ENDPOINTS (USER SIDE)
  // ==========================================
  static const String bengkelTerdekat = '/bengkel/terdekat';
  static const String bengkelDetail = '/bengkel';
  static const String searchBengkel = '/bengkel/search';
  static const String daftarBengkel = '/bengkel/daftar';

  // ==========================================
  // INTERAKSI & LAPORAN ENDPOINTS
  // ==========================================
  static const String laporanBengkel = '/bengkel/lapor';
  static const String submitReview = '/bengkel/review';

  // ==========================================
  // ADMIN ENDPOINTS
  // ==========================================
  static const String adminQueueList = '/admin/queue';
  static const String adminSurveyList = '/admin/survey';
  static const String adminReportList = '/admin/reports';

  // ==========================================
  // FULL URL HELPERS
  // ==========================================
  static String get loginUrl => '$baseUrl$login';
  static String get registerUrl => '$baseUrl$register';
  static String get bengkelTerdekatUrl => '$baseUrl$bengkelTerdekat';
  static String get bengkelDetailUrl => '$baseUrl$bengkelDetail';
  static String get searchBengkelUrl => '$baseUrl$searchBengkel';
  static String get daftarBengkelUrl => '$baseUrl$daftarBengkel';
  static String get laporanBengkelUrl => '$baseUrl$laporanBengkel';
  static String get submitReviewUrl => '$baseUrl$submitReview';
}