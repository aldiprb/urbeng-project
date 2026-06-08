/// Model representasi data Foto Bengkel berdasarkan tabel `foto_bengkel`
class FotoBengkelModel {
  final int id;
  final int bengkelId;
  final String pathFoto;
  final bool isUtama;
  final DateTime? uploadedAt;

  FotoBengkelModel({
    required this.id,
    required this.bengkelId,
    required this.pathFoto,
    required this.isUtama,
    this.uploadedAt,
  });

  /// Factory method untuk memparsing JSON dari API CI4 ke object Dart
  factory FotoBengkelModel.fromJson(Map<String, dynamic> json) {
    return FotoBengkelModel(
      id: json['id'] is int 
          ? json['id'] 
          : int.tryParse(json['id'].toString()) ?? 0,
          
      bengkelId: json['bengkel_id'] is int 
          ? json['bengkel_id'] 
          : int.tryParse(json['bengkel_id'].toString()) ?? 0,
          
      pathFoto: json['path_foto'] ?? '',
      
      isUtama: _parseBoolean(json['is_utama']),
      
      // Parsing timestamp dari PostgreSQL
      uploadedAt: json['uploaded_at'] != null 
          ? DateTime.tryParse(json['uploaded_at'].toString()) 
          : null,
    );
  }

  /// Helper untuk merangkai full URL gambar
  /// Berguna karena CI4 biasanya hanya mengirimkan 'uploads/foto_bengkel/file.jpg'
  String getFullUrl(String baseUrl) {
    if (pathFoto.isEmpty) return '';
    // Jika pathFoto sudah berupa link eksternal (misal dummy data), langsung kembalikan
    if (pathFoto.startsWith('http://') || pathFoto.startsWith('https://')) {
      return pathFoto;
    }
    // Jika menggunakan path lokal server CI4
    // Menghapus slash di awal pathFoto jika ada agar tidak double slash
    final cleanPath = pathFoto.startsWith('/') ? pathFoto.substring(1) : pathFoto;
    return '$baseUrl/$cleanPath';
  }

  /// Helper untuk memastikan parsing boolean
  static bool _parseBoolean(dynamic value) {
    if (value is bool) return value;
    if (value == 1 || value == '1' || value == 't' || value == 'true') return true;
    return false;
  }
}