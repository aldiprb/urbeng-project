import 'dart:convert';
import 'dart:typed_data';

/// Model representasi data Bengkel dari tabel `bengkel` Supabase.
///
/// Model ini kompatibel dengan halaman lama yang memakai:
/// - bengkel.nama
/// - bengkel.kategori
/// - bengkel.jamBuka
/// - bengkel.jamTutup
/// - bengkel.terverifikasi
/// - bengkel.imageUrl
/// - bengkel.jarakMeter
/// - bengkel.jarakFormat
/// - bengkel.isBukaSekarang
///
/// Model ini juga sudah disiapkan untuk kebutuhan review:
/// - bengkel.rating
/// - bengkel.totalUlasan
class BengkelModel {
  final int id;

  // Identitas bengkel
  final String nama;
  final String pemilik;
  final String alamat;
  final String kecamatan;
  final String kategori;
  final String? deskripsi;

  // Kontak
  final String? noWhatsapp;
  final String? noTelepon;

  // Operasional
  final String jamOperasional;

  // Koordinat GPS
  final double latitude;
  final double longitude;

  // Statistik & status
  final double rating;
  final int totalUlasan;
  final String statusVerifikasi;

  // Media
  final String? imageUrl;
  final List<String> fotoLainnya;

  // Data tambahan
  final double? jarakMeter;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BengkelModel({
    required this.id,
    required this.nama,
    this.pemilik = '-',
    required this.alamat,
    required this.kecamatan,
    required this.kategori,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.totalUlasan,
    required this.statusVerifikasi,
    this.jamOperasional = '08:00 - 17:00',
    this.noWhatsapp,
    this.noTelepon,
    this.deskripsi,
    this.imageUrl,
    this.fotoLainnya = const [],
    this.jarakMeter,
    this.createdAt,
    this.updatedAt,
  });

  /// Alias agar tetap cocok dengan kode lama:
  /// bengkel.jamBuka
  String get jamBuka {
    if (_is24Jam(jamOperasional)) return '00:00';

    final times = _extractTimes(jamOperasional);

    if (times.isNotEmpty) return times.first;

    final parts = _splitJamOperasional(jamOperasional);

    if (parts.isEmpty) return '08:00';

    return _normalizeTime(parts.first) ?? '08:00';
  }

  /// Alias agar tetap cocok dengan kode lama:
  /// bengkel.jamTutup
  String get jamTutup {
    if (_is24Jam(jamOperasional)) return '24 Jam';

    final times = _extractTimes(jamOperasional);

    if (times.length >= 2) return times[1];

    final parts = _splitJamOperasional(jamOperasional);

    if (parts.length >= 2) {
      return _normalizeTime(parts[1]) ?? '17:00';
    }

    return '17:00';
  }

  /// Alias agar tetap cocok dengan kode lama:
  /// bengkel.terverifikasi
  bool get terverifikasi {
    final status = statusVerifikasi.toLowerCase().trim();

    return status == 'verified' ||
        status == 'terverifikasi' ||
        status == 'approved' ||
        status == 'aktif' ||
        status == 'active' ||
        status == '1' ||
        status == 'true';
  }

  /// Alias tambahan jika nanti ada kode yang memakai nama jenisLayanan.
  String get jenisLayanan => kategori;

  /// Alias tambahan jika nanti ada kode yang memakai thumbnail.
  String? get thumbnail => imageUrl;

  /// Format jarak untuk UI.
  String get jarakFormat {
    if (jarakMeter == null) return '-';

    if (jarakMeter! >= 1000) {
      return '${(jarakMeter! / 1000).toStringAsFixed(1)} km';
    }

    return '${jarakMeter!.toStringAsFixed(0)} m';
  }

  /// Mengecek status buka/tutup sederhana berdasarkan jam operasional.
  bool get isBukaSekarang {
    try {
      if (_is24Jam(jamOperasional) || _is24Jam(jamTutup)) {
        return true;
      }

      final now = DateTime.now();
      final currentTime = now.hour * 60 + now.minute;

      final bukaParts = jamBuka.split(':');
      final tutupParts = jamTutup.split(':');

      if (bukaParts.length < 2 || tutupParts.length < 2) {
        return false;
      }

      final bukaHour = int.tryParse(bukaParts[0]) ?? 0;
      final bukaMinute = int.tryParse(bukaParts[1]) ?? 0;
      final tutupHour = int.tryParse(tutupParts[0]) ?? 0;
      final tutupMinute = int.tryParse(tutupParts[1]) ?? 0;

      final bukaTime = bukaHour * 60 + bukaMinute;
      final tutupTime = tutupHour * 60 + tutupMinute;

      // Contoh normal: 08:00 - 21:00
      if (bukaTime <= tutupTime) {
        return currentTime >= bukaTime && currentTime <= tutupTime;
      }

      // Contoh lewat tengah malam: 20:00 - 02:00
      return currentTime >= bukaTime || currentTime <= tutupTime;
    } catch (_) {
      return false;
    }
  }

  /// Factory utama untuk data dari Supabase atau API.
  factory BengkelModel.fromMap(Map<String, dynamic> map) {
    final lokasiValue = map['lokasi'] ??
        map['location'] ??
        map['geom'] ??
        map['geometry'];

    final parsedLocation = _parseLokasi(lokasiValue);

    final latitude = _parseDouble(
      map['latitude'] ??
          map['lat'] ??
          map['y'] ??
          parsedLocation.latitude,
    );

    final longitude = _parseDouble(
      map['longitude'] ??
          map['lng'] ??
          map['lon'] ??
          map['x'] ??
          parsedLocation.longitude,
    );

    final jamOperasional = (map['jam_operasional'] ??
            map['jamOperasional'] ??
            _combineJam(
              map['jam_buka'],
              map['jam_tutup'],
            ))
        .toString();

    return BengkelModel(
      id: _parseInt(map['id']),
      nama: (map['nama_bengkel'] ??
              map['nama'] ??
              map['name'] ??
              'Bengkel Tanpa Nama')
          .toString(),
      pemilik: (map['pemilik'] ??
              map['owner'] ??
              map['nama_pemilik'] ??
              '-')
          .toString(),
      alamat: (map['alamat'] ?? map['address'] ?? '').toString(),
      kecamatan: (map['kecamatan'] ?? '').toString(),
      kategori: (map['jenis_layanan'] ??
              map['jenis_bengkel'] ??
              map['kategori'] ??
              map['category'] ??
              'Umum')
          .toString(),
      jamOperasional: jamOperasional,
      noWhatsapp: (map['no_whatsapp'] ??
              map['whatsapp'] ??
              map['noWhatsapp'])
          ?.toString(),
      noTelepon: (map['no_telepon'] ??
              map['telepon'] ??
              map['phone'] ??
              map['noTelepon'])
          ?.toString(),
      statusVerifikasi: (map['status_verifikasi'] ??
              map['statusVerifikasi'] ??
              map['status'] ??
              map['terverifikasi'] ??
              'pending')
          .toString(),
      rating: _parseRating(map),
      totalUlasan: _parseTotalUlasan(map),
      latitude: latitude,
      longitude: longitude,
      imageUrl: (map['thumbnail'] ??
              map['foto_utama'] ??
              map['image_url'] ??
              map['imageUrl'] ??
              map['foto'])
          ?.toString(),
      fotoLainnya: _parseStringList(
        map['foto_lainnya'] ??
            map['fotoLainnya'] ??
            map['images'] ??
            map['gallery'],
      ),
      deskripsi: (map['deskripsi'] ?? map['description'])?.toString(),
      jarakMeter: _parseNullableDouble(
        map['jarak_meter'] ??
            map['jarakMeter'] ??
            map['distance_meter'] ??
            map['distance_m'],
      ),
      createdAt: _parseDateTime(map['created_at'] ?? map['createdAt']),
      updatedAt: _parseDateTime(map['updated_at'] ?? map['updatedAt']),
    );
  }

  /// Alias kalau repository lama masih memanggil fromJson().
  factory BengkelModel.fromJson(Map<String, dynamic> json) {
    return BengkelModel.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_bengkel': nama,
      'pemilik': pemilik,
      'alamat': alamat,
      'kecamatan': kecamatan,
      'no_whatsapp': noWhatsapp,
      'no_telepon': noTelepon,
      'jenis_layanan': kategori,
      'jam_operasional': jamOperasional,
      'status_verifikasi': statusVerifikasi,
      'rating': rating,
      'total_ulasan': totalUlasan,
      'lokasi': 'POINT($longitude $latitude)',
      'thumbnail': imageUrl,
      'foto_lainnya': fotoLainnya,
      'deskripsi': deskripsi,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  BengkelModel copyWith({
    int? id,
    String? nama,
    String? pemilik,
    String? alamat,
    String? kecamatan,
    String? kategori,
    String? deskripsi,
    String? noWhatsapp,
    String? noTelepon,
    String? jamOperasional,
    double? latitude,
    double? longitude,
    double? rating,
    int? totalUlasan,
    String? statusVerifikasi,
    String? imageUrl,
    List<String>? fotoLainnya,
    double? jarakMeter,
    bool clearJarakMeter = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BengkelModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      pemilik: pemilik ?? this.pemilik,
      alamat: alamat ?? this.alamat,
      kecamatan: kecamatan ?? this.kecamatan,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      noWhatsapp: noWhatsapp ?? this.noWhatsapp,
      noTelepon: noTelepon ?? this.noTelepon,
      jamOperasional: jamOperasional ?? this.jamOperasional,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      totalUlasan: totalUlasan ?? this.totalUlasan,
      statusVerifikasi: statusVerifikasi ?? this.statusVerifikasi,
      imageUrl: imageUrl ?? this.imageUrl,
      fotoLainnya: fotoLainnya ?? this.fotoLainnya,
      jarakMeter: clearJarakMeter ? null : jarakMeter ?? this.jarakMeter,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _parseRating(Map<String, dynamic> map) {
    final directRating = map['rating'] ??
        map['rating_avg'] ??
        map['avg_rating'] ??
        map['average_rating'];

    if (directRating != null) {
      return _parseDouble(directRating);
    }

    final reviews = map['reviews'] ?? map['ulasan'];

    if (reviews is List && reviews.isNotEmpty) {
      int total = 0;
      int count = 0;

      for (final item in reviews) {
        if (item is Map) {
          final rating = item['rating'];

          if (rating != null) {
            total += _parseInt(rating);
            count++;
          }
        }
      }

      if (count > 0) {
        return total / count;
      }
    }

    return 0.0;
  }

  static int _parseTotalUlasan(Map<String, dynamic> map) {
    final directTotal = map['total_ulasan'] ??
        map['jumlah_ulasan'] ??
        map['review_count'] ??
        map['reviews_count'] ??
        map['totalReviews'] ??
        map['total_review'];

    if (directTotal != null) {
      return _parseInt(directTotal);
    }

    final reviews = map['reviews'] ?? map['ulasan'];

    if (reviews is List) {
      if (reviews.isEmpty) return 0;

      final first = reviews.first;

      if (first is Map && first.containsKey('count')) {
        return _parseInt(first['count']);
      }

      return reviews.length;
    }

    if (reviews is Map && reviews.containsKey('count')) {
      return _parseInt(reviews['count']);
    }

    return 0;
  }

  static String _combineJam(dynamic jamBuka, dynamic jamTutup) {
    final buka = jamBuka?.toString();
    final tutup = jamTutup?.toString();

    if (buka == null && tutup == null) return '08:00 - 17:00';
    if (buka != null && tutup == null) return buka;
    if (buka == null && tutup != null) return tutup;

    return '$buka - $tutup';
  }

  static bool _is24Jam(String value) {
    final text = value.toLowerCase().trim();

    return text.contains('24 jam') ||
        text.contains('24jam') ||
        text == '24' ||
        text == '24:00' ||
        text == '00:00 - 24:00' ||
        text == '00:00-24:00';
  }

  static List<String> _extractTimes(String value) {
    final text = value.trim();

    if (_is24Jam(text)) {
      return const ['00:00', '24 Jam'];
    }

    final matches = RegExp(r'(\d{1,2})[:.](\d{2})').allMatches(text);

    return matches.map((match) {
      final hour = (match.group(1) ?? '0').padLeft(2, '0');
      final minute = match.group(2) ?? '00';

      return '$hour:$minute';
    }).toList();
  }

  static List<String> _splitJamOperasional(String value) {
    final text = value.trim();

    if (text.contains('-')) {
      return text
          .split('-')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    if (text.contains('–')) {
      return text
          .split('–')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return [text];
  }

  static String? _normalizeTime(String value) {
    final text = value.trim();

    final match = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(text);

    if (match == null) return null;

    final hour = (match.group(1) ?? '0').padLeft(2, '0');
    final minute = match.group(2) ?? '00';

    return '$hour:$minute';
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();

    final text = value.toString().trim();

    if (text.isEmpty || text == 'null') return 0;

    final direct = int.tryParse(text);

    if (direct != null) return direct;

    final asDouble = double.tryParse(text.replaceAll(',', '.'));

    if (asDouble != null) return asDouble.toInt();

    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();

    final text = value.toString().trim().replaceAll(',', '.');

    if (text.isEmpty || text == 'null') return 0.0;

    return double.tryParse(text) ?? 0.0;
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;

    return _parseDouble(value);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }

    final text = value.toString().trim();

    if (text.isEmpty || text == 'null') return [];

    try {
      final decoded = jsonDecode(text);

      if (decoded is List) {
        return decoded
            .map((item) => item.toString())
            .where((item) => item.trim().isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Lanjut fallback manual di bawah.
    }

    if (text.startsWith('[') && text.endsWith(']')) {
      final cleaned = text
          .replaceAll('[', '')
          .replaceAll(']', '')
          .replaceAll('"', '')
          .replaceAll("'", '');

      if (cleaned.trim().isEmpty) return [];

      return cleaned
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    if (text.contains(',')) {
      return text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return [text];
  }

  /// Parser lokasi dari beberapa kemungkinan format:
  ///
  /// 1. POINT(98.123 3.456)
  /// 2. Map GeoJSON: {coordinates: [lng, lat]}
  /// 3. WKB/EWKB PostGIS hex: 0101000020E6100000...
  ///
  /// Jika gagal diparse, lokasi dikembalikan 0,0 agar UI bisa
  /// menganggap koordinat tidak valid, bukan memaksa semua marker ke Medan.
  static _ParsedLocation _parseLokasi(dynamic value) {
    if (value == null) {
      return const _ParsedLocation(latitude: 0.0, longitude: 0.0);
    }

    if (value is Map) {
      final coordinates = value['coordinates'];

      if (coordinates is List && coordinates.length >= 2) {
        return _ParsedLocation(
          longitude: _parseDouble(coordinates[0]),
          latitude: _parseDouble(coordinates[1]),
        );
      }

      final lat = value['lat'] ?? value['latitude'];
      final lng = value['lng'] ?? value['lon'] ?? value['longitude'];

      if (lat != null && lng != null) {
        return _ParsedLocation(
          latitude: _parseDouble(lat),
          longitude: _parseDouble(lng),
        );
      }
    }

    final text = value.toString().trim();

    final pointMatch = RegExp(
      r'POINT\s*\(\s*([-\d.]+)\s+([-\d.]+)\s*\)',
      caseSensitive: false,
    ).firstMatch(text);

    if (pointMatch != null) {
      return _ParsedLocation(
        longitude: _parseDouble(pointMatch.group(1)),
        latitude: _parseDouble(pointMatch.group(2)),
      );
    }

    final wkbLocation = _parseWkbHexPoint(text);

    if (wkbLocation != null) {
      return wkbLocation;
    }

    return const _ParsedLocation(latitude: 0.0, longitude: 0.0);
  }

  /// Parser sederhana untuk WKB/EWKB POINT.
  ///
  /// Contoh umum PostGIS:
  /// - 0101000000...
  /// - 0101000020E6100000...
  static _ParsedLocation? _parseWkbHexPoint(String value) {
    final hex = value.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');

    if (hex.length < 42 || hex.length.isOdd) {
      return null;
    }

    try {
      final bytes = Uint8List(hex.length ~/ 2);

      for (int i = 0; i < bytes.length; i++) {
        final byteText = hex.substring(i * 2, i * 2 + 2);
        bytes[i] = int.parse(byteText, radix: 16);
      }

      final data = ByteData.sublistView(bytes);

      final byteOrder = data.getUint8(0);
      final endian = byteOrder == 1 ? Endian.little : Endian.big;

      final typeWithFlags = data.getUint32(1, endian);
      final hasSrid = (typeWithFlags & 0x20000000) != 0;
      final baseType = typeWithFlags & 0x000000FF;

      // 1 = POINT
      if (baseType != 1) {
        return null;
      }

      int offset = 5;

      if (hasSrid) {
        offset += 4;
      }

      if (bytes.length < offset + 16) {
        return null;
      }

      final longitude = data.getFloat64(offset, endian);
      final latitude = data.getFloat64(offset + 8, endian);

      if (latitude < -90 ||
          latitude > 90 ||
          longitude < -180 ||
          longitude > 180) {
        return null;
      }

      return _ParsedLocation(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {
      return null;
    }
  }
}

class _ParsedLocation {
  final double latitude;
  final double longitude;

  const _ParsedLocation({
    required this.latitude,
    required this.longitude,
  });
}