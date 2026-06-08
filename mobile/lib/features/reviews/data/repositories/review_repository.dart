import '../../../../core/services/supabase_service.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final _client = SupabaseService.client;

  /// Mengambil semua ulasan berdasarkan ID bengkel.
  Future<List<ReviewModel>> getReviewsByBengkelId(int bengkelId) async {
    try {
      final response = await _client
          .from('reviews')
          .select()
          .eq('bengkel_id', bengkelId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ReviewModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat ulasan bengkel: $e');
    }
  }

  /// Mengambil jumlah ulasan berdasarkan ID bengkel.
  Future<int> getTotalReviewsByBengkelId(int bengkelId) async {
    try {
      final reviews = await getReviewsByBengkelId(bengkelId);
      return reviews.length;
    } catch (e) {
      throw Exception('Gagal menghitung ulasan bengkel: $e');
    }
  }

  /// Mengambil rata-rata rating berdasarkan ID bengkel.
  Future<double> getAverageRatingByBengkelId(int bengkelId) async {
    try {
      final reviews = await getReviewsByBengkelId(bengkelId);

      if (reviews.isEmpty) return 0.0;

      final totalRating = reviews.fold<int>(
        0,
        (total, review) => total + review.rating,
      );

      return totalRating / reviews.length;
    } catch (e) {
      throw Exception('Gagal menghitung rating bengkel: $e');
    }
  }

  /// Menambahkan ulasan baru ke tabel reviews.
  Future<ReviewModel> submitReview({
    required int bengkelId,
    required int userId,
    required int rating,
    required String ulasan,
  }) async {
    try {
      final normalizedRating = rating.clamp(1, 5);

      final payload = {
        'bengkel_id': bengkelId,
        'user_id': userId,
        'rating': normalizedRating,
        'ulasan': ulasan.trim(),
      };

      final response = await _client
          .from('reviews')
          .insert(payload)
          .select()
          .single();

      final review = ReviewModel.fromMap(response);

      /// Update rating bengkel tidak boleh membuat submit review gagal.
      /// Jadi kalau update rating gagal, review tetap dianggap berhasil tersimpan.
      try {
        await updateBengkelRatingSummary(bengkelId);
      } catch (_) {
        // Diabaikan agar review tetap sukses.
      }

      return review;
    } catch (e) {
      throw Exception('Gagal mengirim ulasan: $e');
    }
  }

  /// Menghapus ulasan berdasarkan ID.
  Future<void> deleteReview({
    required int reviewId,
    required int bengkelId,
  }) async {
    try {
      await _client.from('reviews').delete().eq('id', reviewId);

      try {
        await updateBengkelRatingSummary(bengkelId);
      } catch (_) {
        // Diabaikan agar hapus review tetap sukses.
      }
    } catch (e) {
      throw Exception('Gagal menghapus ulasan: $e');
    }
  }

  /// Update rating rata-rata pada tabel bengkel.
  ///
  /// Catatan:
  /// Tabel `bengkel` kamu belum punya kolom `total_ulasan`,
  /// jadi kode ini hanya update kolom `rating`.
  Future<void> updateBengkelRatingSummary(int bengkelId) async {
    try {
      final reviews = await getReviewsByBengkelId(bengkelId);

      final totalRating = reviews.fold<int>(
        0,
        (total, review) => total + review.rating,
      );

      final averageRating = reviews.isEmpty ? 0.0 : totalRating / reviews.length;

      await _client.from('bengkel').update({
        'rating': double.parse(averageRating.toStringAsFixed(1)),
      }).eq('id', bengkelId);
    } catch (e) {
      throw Exception('Gagal memperbarui rating bengkel: $e');
    }
  }
}