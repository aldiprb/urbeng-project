import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/bengkel_model.dart';
import '../../../reviews/data/models/review_model.dart';
import '../../../reviews/data/repositories/review_repository.dart';
import '../../../reviews/presentation/pages/review_form_page.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

final bengkelReviewsProvider =
    FutureProvider.family<List<ReviewModel>, int>((ref, bengkelId) async {
  final repository = ref.read(reviewRepositoryProvider);
  return repository.getReviewsByBengkelId(bengkelId);
});

class BengkelDetailPage extends ConsumerWidget {
  final BengkelModel bengkel;

  const BengkelDetailPage({
    super.key,
    required this.bengkel,
  });

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color crimsonDark = Color(0xFF991B1B);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE5E7EB);
  static const Color pageBg = Color(0xFFF5F4F2);
  static const Color warning = Color(0xFFF59E0B);

  Future<void> _hubungiWhatsApp(BuildContext context, String? noWa) async {
    if (noWa == null || noWa.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp tidak tersedia.')),
      );
      return;
    }

    String formattedNumber = noWa.replaceAll(RegExp(r'[^0-9]'), '');

    if (formattedNumber.startsWith('0')) {
      formattedNumber = '62${formattedNumber.substring(1)}';
    }

    final Uri waUrl = Uri.parse('https://wa.me/$formattedNumber');

    if (await canLaunchUrl(waUrl)) {
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka WhatsApp.')),
      );
    }
  }

  Future<void> _bukaGoogleMaps(
    BuildContext context,
    double lat,
    double lng,
  ) async {
    final Uri mapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );

    if (await canLaunchUrl(mapsUrl)) {
      await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka Google Maps.')),
      );
    }
  }

  double _averageRating(List<ReviewModel> reviews) {
    if (reviews.isEmpty) return bengkel.rating;

    final total = reviews.fold<int>(
      0,
      (sum, review) => sum + review.rating,
    );

    return total / reviews.length;
  }

  Future<void> _openReviewForm(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewFormPage(
          bengkelId: bengkel.id,
          namaBengkel: bengkel.nama,
        ),
      ),
    );

    if (result == true) {
      ref.invalidate(bengkelReviewsProvider(bengkel.id));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ulasan berhasil dimuat ulang.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(bengkelReviewsProvider(bengkel.id));

    final reviews = reviewsAsync.valueOrNull ?? [];
    final reviewCount = reviewsAsync.maybeWhen(
      data: (data) => data.length,
      orElse: () => bengkel.totalUlasan,
    );

    final displayRating = reviews.isEmpty ? bengkel.rating : _averageRating(reviews);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Detail Bengkel',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: border),
        ),
      ),
      body: RefreshIndicator(
        color: crimsonRed,
        onRefresh: () async {
          ref.invalidate(bengkelReviewsProvider(bengkel.id));
          await ref.read(bengkelReviewsProvider(bengkel.id).future);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 900;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 18,
                vertical: isWide ? 32 : 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeaderSection(
                        bengkel: bengkel,
                        displayRating: displayRating,
                        reviewCount: reviewCount,
                      ),
                      const SizedBox(height: 24),
                      _HeroGallery(bengkel: bengkel),
                      const SizedBox(height: 28),

                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 8,
                              child: Column(
                                children: [
                                  _AboutPanel(bengkel: bengkel),
                                  const SizedBox(height: 24),
                                  _ReviewPanel(
                                    bengkel: bengkel,
                                    reviewsAsync: reviewsAsync,
                                    displayRating: displayRating,
                                    onWriteReview: () {
                                      _openReviewForm(context, ref);
                                    },
                                    onRefresh: () {
                                      ref.invalidate(
                                        bengkelReviewsProvider(bengkel.id),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 4,
                              child: _ContactPanel(
                                bengkel: bengkel,
                                onWhatsapp: () {
                                  _hubungiWhatsApp(
                                    context,
                                    bengkel.noWhatsapp,
                                  );
                                },
                                onMaps: () {
                                  _bukaGoogleMaps(
                                    context,
                                    bengkel.latitude,
                                    bengkel.longitude,
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _AboutPanel(bengkel: bengkel),
                            const SizedBox(height: 24),
                            _ContactPanel(
                              bengkel: bengkel,
                              onWhatsapp: () {
                                _hubungiWhatsApp(
                                  context,
                                  bengkel.noWhatsapp,
                                );
                              },
                              onMaps: () {
                                _bukaGoogleMaps(
                                  context,
                                  bengkel.latitude,
                                  bengkel.longitude,
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                            _ReviewPanel(
                              bengkel: bengkel,
                              reviewsAsync: reviewsAsync,
                              displayRating: displayRating,
                              onWriteReview: () {
                                _openReviewForm(context, ref);
                              },
                              onRefresh: () {
                                ref.invalidate(
                                  bengkelReviewsProvider(bengkel.id),
                                );
                              },
                            ),
                          ],
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final BengkelModel bengkel;
  final double displayRating;
  final int reviewCount;

  const _HeaderSection({
    required this.bengkel,
    required this.displayRating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      runSpacing: 16,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: BengkelDetailPage.crimsonRed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'URBENG MITRA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                bengkel.nama,
                style: const TextStyle(
                  color: BengkelDetailPage.ink,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: BengkelDetailPage.crimsonRed,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      bengkel.kecamatan,
                      style: const TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _StarDisplay(rating: displayRating),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: BengkelDetailPage.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(text: displayRating.toStringAsFixed(1)),
                  TextSpan(
                    text: ' / 5.0 ($reviewCount Ulasan)',
                    style: const TextStyle(
                      color: BengkelDetailPage.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroGallery extends StatelessWidget {
  final BengkelModel bengkel;

  const _HeroGallery({required this.bengkel});

  @override
  Widget build(BuildContext context) {
    final images = <String?>[
      bengkel.imageUrl,
      bengkel.imageUrl,
      bengkel.imageUrl,
      bengkel.imageUrl,
      bengkel.imageUrl,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 700;

        if (isMobile) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 250,
              width: double.infinity,
              child: _NetworkImageBox(
                imageUrl: images.first,
                isMain: true,
              ),
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 410,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _NetworkImageBox(
                    imageUrl: images[0],
                    isMain: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: _NetworkImageBox(imageUrl: images[1]),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _NetworkImageBox(imageUrl: images[2]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: _NetworkImageBox(imageUrl: images[3]),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _NetworkImageBox(imageUrl: images[4]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AboutPanel extends StatelessWidget {
  final BengkelModel bengkel;

  const _AboutPanel({required this.bengkel});

  @override
  Widget build(BuildContext context) {
    final layanan = bengkel.kategori
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final layananFinal = layanan.isEmpty ? ['Servis kendaraan'] : layanan;

    return _SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tentang Bengkel',
            style: TextStyle(
              color: BengkelDetailPage.ink,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Bengkel ${bengkel.nama} merupakan mitra UrBeng yang berlokasi di '
            '${bengkel.kecamatan}. Bengkel ini dapat membantu kebutuhan servis '
            'dan perbaikan kendaraan Anda.',
            style: const TextStyle(
              color: BengkelDetailPage.muted,
              fontSize: 15,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: BengkelDetailPage.border),
          const SizedBox(height: 22),
          const Text(
            'Layanan Tersedia',
            style: TextStyle(
              color: BengkelDetailPage.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: layananFinal.map((layanan) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: BengkelDetailPage.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.handyman_rounded,
                      color: BengkelDetailPage.crimsonRed,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      layanan,
                      style: const TextStyle(
                        color: BengkelDetailPage.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ContactPanel extends StatelessWidget {
  final BengkelModel bengkel;
  final VoidCallback onWhatsapp;
  final VoidCallback onMaps;

  const _ContactPanel({
    required this.bengkel,
    required this.onWhatsapp,
    required this.onMaps,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Kontak',
            style: TextStyle(
              color: BengkelDetailPage.ink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: BengkelDetailPage.border),
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.access_time_filled_rounded,
            title: 'Jam Operasional',
            value: '${bengkel.jamBuka} - ${bengkel.jamTutup}',
            trailing: _StatusBadge(isOpen: bengkel.isBukaSekarang),
          ),
          const SizedBox(height: 18),
          _InfoRow(
            icon: Icons.person_pin_rounded,
            title: 'Kategori',
            value: bengkel.kategori,
          ),
          const SizedBox(height: 18),
          _InfoRow(
            icon: Icons.location_on_rounded,
            title: 'Alamat Lengkap',
            value: bengkel.alamat,
          ),
          if (bengkel.jarakFormat != '-') ...[
            const SizedBox(height: 18),
            _InfoRow(
              icon: Icons.near_me_rounded,
              title: 'Jarak',
              value: 'Berjarak ${bengkel.jarakFormat} dari lokasi Anda',
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onWhatsapp,
              icon: const Icon(Icons.chat_rounded),
              label: const Text('Hubungi via WhatsApp'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                elevation: 0,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _MapPreview(
            namaBengkel: bengkel.nama,
            lat: bengkel.latitude,
            lng: bengkel.longitude,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: onMaps,
              icon: const Icon(Icons.turn_right_rounded),
              label: const Text('Buka Navigasi Google Maps'),
              style: OutlinedButton.styleFrom(
                foregroundColor: BengkelDetailPage.crimsonRed,
                side: const BorderSide(
                  color: BengkelDetailPage.crimsonRed,
                  width: 1.2,
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewPanel extends StatelessWidget {
  final BengkelModel bengkel;
  final AsyncValue<List<ReviewModel>> reviewsAsync;
  final double displayRating;
  final VoidCallback onWriteReview;
  final VoidCallback onRefresh;

  const _ReviewPanel({
    required this.bengkel,
    required this.reviewsAsync,
    required this.displayRating,
    required this.onWriteReview,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfacePanel(
      child: reviewsAsync.when(
        loading: () {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ulasan Pengendara',
                style: TextStyle(
                  color: BengkelDetailPage.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: Column(
                  children: const [
                    CircularProgressIndicator(
                      color: BengkelDetailPage.crimsonRed,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Memuat ulasan...',
                      style: TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ulasan Pengendara',
                style: TextStyle(
                  color: BengkelDetailPage.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: BengkelDetailPage.crimsonRed.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: BengkelDetailPage.crimsonRed.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: BengkelDetailPage.crimsonRed,
                      size: 34,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Gagal memuat ulasan',
                      style: TextStyle(
                        color: BengkelDetailPage.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: onRefresh,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BengkelDetailPage.crimsonRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        data: (reviews) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ulasan Pengendara (${reviews.length})',
                style: const TextStyle(
                  color: BengkelDetailPage.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BengkelDetailPage.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bagaimana pengalamanmu?',
                      style: TextStyle(
                        color: BengkelDetailPage.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Berikan ulasan untuk membantu pengendara lain menemukan bengkel terbaik.',
                      style: TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: onWriteReview,
                        icon: const Icon(Icons.rate_review_rounded, size: 18),
                        label: const Text('Tulis Ulasan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BengkelDetailPage.crimsonRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (reviews.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Belum ada ulasan untuk bengkel ini. Jadilah yang pertama!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              else ...[
                _ReviewSummaryCard(
                  reviewCount: reviews.length,
                  averageRating: displayRating,
                ),
                const SizedBox(height: 18),
                Column(
                  children: reviews.map((review) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ReviewItemCard(review: review),
                    );
                  }).toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ReviewSummaryCard extends StatelessWidget {
  final int reviewCount;
  final double averageRating;

  const _ReviewSummaryCard({
    required this.reviewCount,
    required this.averageRating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BengkelDetailPage.crimsonRed.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: BengkelDetailPage.crimsonRed.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: BengkelDetailPage.crimsonRed,
            ),
            alignment: Alignment.center,
            child: Text(
              averageRating.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan Rating',
                  style: TextStyle(
                    color: BengkelDetailPage.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                _StarDisplay(rating: averageRating, size: 18),
                const SizedBox(height: 4),
                Text(
                  '$reviewCount pengendara sudah memberikan ulasan.',
                  style: const TextStyle(
                    color: BengkelDetailPage.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItemCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewItemCard({
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BengkelDetailPage.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: BengkelDetailPage.crimsonRed,
            child: Text(
              review.initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: BengkelDetailPage.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      review.tanggalFormat,
                      style: const TextStyle(
                        color: BengkelDetailPage.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                _StarDisplay(
                  rating: review.rating.toDouble(),
                  size: 17,
                ),
                const SizedBox(height: 8),
                Text(
                  review.ulasan.isEmpty ? '-' : review.ulasan,
                  style: const TextStyle(
                    color: BengkelDetailPage.muted,
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SurfacePanel extends StatelessWidget {
  final Widget child;

  const _SurfacePanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BengkelDetailPage.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: BengkelDetailPage.crimsonRed,
          size: 22,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: BengkelDetailPage.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: BengkelDetailPage.muted,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isOpen;

  const _StatusBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isOpen
            ? const Color(0xFFDCFCE7)
            : BengkelDetailPage.crimsonRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isOpen ? 'BUKA' : 'TUTUP',
        style: TextStyle(
          color: isOpen ? const Color(0xFF166534) : BengkelDetailPage.crimsonRed,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _StarDisplay extends StatelessWidget {
  final double rating;
  final double size;

  const _StarDisplay({
    required this.rating,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final roundedRating = rating.round().clamp(0, 5);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < roundedRating;

        return Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: BengkelDetailPage.warning,
          size: size,
        );
      }),
    );
  }
}

class _NetworkImageBox extends StatelessWidget {
  final String? imageUrl;
  final bool isMain;

  const _NetworkImageBox({
    required this.imageUrl,
    this.isMain = false,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return _PlaceholderImage(isMain: isMain);
        },
      );
    }

    return _PlaceholderImage(isMain: isMain);
  }
}

class _PlaceholderImage extends StatelessWidget {
  final bool isMain;

  const _PlaceholderImage({required this.isMain});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: isMain ? BengkelDetailPage.crimsonRed : const Color(0xFFE5E7EB),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.storefront_rounded,
            color: isMain ? Colors.white : const Color(0xFFA3A8B8),
            size: isMain ? 72 : 42,
          ),
          const SizedBox(height: 8),
          Text(
            'UrBeng',
            style: TextStyle(
              color: isMain ? Colors.white : const Color(0xFFA3A8B8),
              fontWeight: FontWeight.w900,
              fontSize: isMain ? 20 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  final String namaBengkel;
  final double lat;
  final double lng;

  const _MapPreview({
    required this.namaBengkel,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BengkelDetailPage.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MapGridPainter(),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: BengkelDetailPage.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: BengkelDetailPage.crimsonRed,
                    size: 42,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    namaBengkel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: BengkelDetailPage.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$lat, $lng',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: BengkelDetailPage.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;

    const gap = 32.0;

    for (double x = 0; x <= size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }

    for (double y = 0; y <= size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}