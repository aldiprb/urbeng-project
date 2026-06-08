import 'dart:math' as math;

import '../../../../core/services/supabase_service.dart';
import '../models/bengkel_model.dart';

class BengkelRepository {
  final _client = SupabaseService.client;

  /// Mengambil seluruh bengkel yang sudah verified.
  Future<List<BengkelModel>> getBengkelList() async {
    try {
      final response = await _client
          .from('bengkel')
          .select()
          .eq('status_verifikasi', 'verified')
          .order('rating', ascending: false);

      return (response as List)
          .map((item) => BengkelModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat daftar bengkel: $e');
    }
  }

  /// Mengambil bengkel terdekat berdasarkan lokasi user.
  ///
  /// Catatan radius:
  /// - radius: 5  = 5 km
  /// - radius: 10 = 10 km
  /// - radius: 3000 = 3000 meter
  ///
  /// Jadi aman dipakai untuk UI radius 5 km / 10 km.
  Future<List<BengkelModel>> getBengkelTerdekat({
    required double lat,
    required double lng,
    int radius = 5,
    String? query,
  }) async {
    try {
      final radiusMeter = _normalizeRadiusToMeter(radius);
      final q = query?.trim().toLowerCase() ?? '';

      final response = await _client
          .from('bengkel')
          .select()
          .eq('status_verifikasi', 'verified')
          .order('rating', ascending: false);

      final bengkelList = (response as List)
          .map((item) => BengkelModel.fromMap(item as Map<String, dynamic>))
          .where((bengkel) {
        final hasValidCoordinate = bengkel.latitude != 0.0 &&
            bengkel.longitude != 0.0 &&
            bengkel.latitude >= -90 &&
            bengkel.latitude <= 90 &&
            bengkel.longitude >= -180 &&
            bengkel.longitude <= 180;

        if (!hasValidCoordinate) return false;

        if (q.isEmpty) return true;

        final searchableText = [
          bengkel.nama,
          bengkel.alamat,
          bengkel.kecamatan,
          bengkel.kategori,
          bengkel.noWhatsapp ?? '',
        ].join(' ').toLowerCase();

        return searchableText.contains(q);
      }).toList();

      final filtered = bengkelList.where((bengkel) {
        final distance = _calculateDistanceMeter(
          lat,
          lng,
          bengkel.latitude,
          bengkel.longitude,
        );

        return distance <= radiusMeter;
      }).map((bengkel) {
        final distance = _calculateDistanceMeter(
          lat,
          lng,
          bengkel.latitude,
          bengkel.longitude,
        );

        return bengkel.copyWith(jarakMeter: distance);
      }).toList();

      filtered.sort((a, b) {
        final jarakA = a.jarakMeter ?? double.infinity;
        final jarakB = b.jarakMeter ?? double.infinity;
        return jarakA.compareTo(jarakB);
      });

      return filtered;
    } catch (e) {
      throw Exception('Gagal memuat bengkel terdekat: $e');
    }
  }

  /// Mengambil detail bengkel berdasarkan ID.
  Future<BengkelModel> getBengkelDetail(int id) async {
    try {
      final response = await _client
          .from('bengkel')
          .select()
          .eq('id', id)
          .single();

      return BengkelModel.fromMap(response);
    } catch (e) {
      throw Exception('Gagal memuat detail bengkel: $e');
    }
  }

  /// Mencari bengkel berdasarkan nama, alamat, kecamatan, atau jenis layanan.
  Future<List<BengkelModel>> searchBengkel(String query) async {
    try {
      final q = query.trim();

      if (q.isEmpty) {
        return getBengkelList();
      }

      final response = await _client
          .from('bengkel')
          .select()
          .eq('status_verifikasi', 'verified')
          .or(
            'nama_bengkel.ilike.%$q%,alamat.ilike.%$q%,kecamatan.ilike.%$q%,jenis_layanan.ilike.%$q%',
          )
          .order('rating', ascending: false);

      return (response as List)
          .map((item) => BengkelModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Pencarian bengkel gagal: $e');
    }
  }

  /// Mengirim pendaftaran bengkel baru.
  Future<Map<String, dynamic>> submitPendaftaran({
    required String namaBengkel,
    required String pemilik,
    required String alamat,
    required String kecamatan,
    required String noWhatsapp,
    required String jenisLayanan,
    required String jamOperasional,
    required double latitude,
    required double longitude,
    String? thumbnail,
    List<String> fotoLainnya = const [],
    String? deskripsi,
  }) async {
    try {
      final payload = {
        'nama_bengkel': namaBengkel,
        'pemilik': pemilik,
        'alamat': alamat,
        'kecamatan': kecamatan,
        'no_whatsapp': noWhatsapp,
        'jenis_layanan': jenisLayanan,
        'jam_operasional': jamOperasional,
        'status_verifikasi': 'pending',
        'rating': 0,
        'thumbnail': thumbnail,
        'foto_lainnya': fotoLainnya,
        'deskripsi': deskripsi,
        'lokasi': 'POINT($longitude $latitude)',
      };

      final response = await _client
          .from('bengkel')
          .insert(payload)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Gagal mengirim pendaftaran bengkel: $e');
    }
  }

  /// Mengirim pendaftaran bengkel dari Map.
  Future<Map<String, dynamic>> submitPendaftaranFromMap({
    required Map<String, dynamic> data,
  }) async {
    try {
      final latitude = _parseDouble(data['latitude']);
      final longitude = _parseDouble(data['longitude']);

      final payload = {
        'nama_bengkel': data['nama_bengkel'],
        'pemilik': data['pemilik'],
        'alamat': data['alamat'],
        'kecamatan': data['kecamatan'],
        'no_whatsapp': data['no_whatsapp'],
        'jenis_layanan': data['jenis_layanan'],
        'jam_operasional': data['jam_operasional'],
        'status_verifikasi': 'pending',
        'rating': 0,
        'thumbnail': data['thumbnail'],
        'foto_lainnya': data['foto_lainnya'] ?? [],
        'deskripsi': data['deskripsi'],
        'lokasi': 'POINT($longitude $latitude)',
      };

      final response = await _client
          .from('bengkel')
          .insert(payload)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Gagal mengirim pendaftaran bengkel: $e');
    }
  }

  /// Mengirim laporan masalah data bengkel.
  Future<Map<String, dynamic>> submitLaporan({
    required int bengkelId,
    required String kategori,
    String? deskripsi,
    int? userId,
  }) async {
    try {
      final response = await _client
          .from('laporan_bengkel')
          .insert({
            'bengkel_id': bengkelId,
            'user_id': userId,
            'kategori': kategori,
            'deskripsi': deskripsi,
            'status': 'pending',
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Gagal mengirim laporan: $e');
    }
  }

  /// Mengambil bengkel berdasarkan status verifikasi.
  Future<List<BengkelModel>> getBengkelByStatus(String status) async {
    try {
      final response = await _client
          .from('bengkel')
          .select()
          .eq('status_verifikasi', status)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => BengkelModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat bengkel status $status: $e');
    }
  }

  /// Update status verifikasi bengkel.
  Future<void> updateStatusVerifikasi({
    required int bengkelId,
    required String status,
  }) async {
    try {
      await _client.from('bengkel').update({
        'status_verifikasi': status,
      }).eq('id', bengkelId);
    } catch (e) {
      throw Exception('Gagal memperbarui status verifikasi: $e');
    }
  }

  /// Mengubah input radius menjadi meter.
  ///
  /// Jika radius kecil seperti 5 atau 10, dianggap kilometer.
  /// Jika radius besar seperti 3000 atau 10000, dianggap meter.
  int _normalizeRadiusToMeter(int radius) {
    if (radius <= 0) return 5000;

    if (radius <= 100) {
      return radius * 1000;
    }

    return radius;
  }

  /// Menghitung jarak antar dua koordinat menggunakan rumus Haversine.
  double _calculateDistanceMeter(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0;

    final dLat = _degreeToRadian(lat2 - lat1);
    final dLon = _degreeToRadian(lon2 - lon1);

    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_degreeToRadian(lat1)) *
            math.cos(_degreeToRadian(lat2)) *
            math.pow(math.sin(dLon / 2), 2);

    final c = 2 * math.atan2(
      math.sqrt(a),
      math.sqrt(1 - a),
    );

    return earthRadius * c;
  }

  double _degreeToRadian(double degree) {
    return degree * math.pi / 180;
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0.0;
  }
}