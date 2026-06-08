/// Model representasi data User berdasarkan tabel `users` di PostgreSQL
class UserModel {
  final int id;
  final String nama;
  final String email;
  final String? noTelepon;
  final String role; // 'user' atau 'admin'
  final bool aktif;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    this.noTelepon,
    required this.role,
    this.aktif = true,
  });

  /// Factory method untuk memparsing JSON dari API CI4 ke object Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      // Parsing ID yang aman (berjaga-jaga jika CI4 mengembalikan String dari BIGINT)
      id: json['id'] is int 
          ? json['id'] 
          : int.tryParse(json['id'].toString()) ?? 0,
      
      nama: json['nama'] ?? 'Pengguna',
      email: json['email'] ?? '',
      noTelepon: json['no_telepon'],
      role: json['role'] ?? 'user',
      
      // PostgreSQL kadang mengembalikan boolean sebagai 't'/'f' atau 1/0 jika via API
      aktif: _parseBoolean(json['aktif']),
    );
  }

  /// Mengubah object Dart kembali ke format JSON (berguna untuk caching/Shared Preferences)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'no_telepon': noTelepon,
      'role': role,
      'aktif': aktif,
    };
  }

  /// Helper untuk memastikan nilai aktif/status terbaca sebagai boolean murni
  static bool _parseBoolean(dynamic value) {
    if (value is bool) return value;
    if (value == 1 || value == '1' || value == 't' || value == 'true') return true;
    return false;
  }
}