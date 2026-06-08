import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../../bengkel/presentation/pages/bengkel_list_page.dart';
import '../../../bengkel/presentation/pages/bengkel_detail_page.dart';
import '../../../registration/presentation/pages/bengkel_registration_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _selectedIndex = 0;

  static const Color crimsonRed = Color(0xFFB91C1C);
  static const Color crimsonDark = Color(0xFF8B1515);
  static const Color crimsonLight = Color(0xFFFFF1F2);
  static const Color crimsonBorder = Color(0xFFFECACA);
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFFEE2E2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _selectedIndex == 1
          ? const BengkelListPage()
          : _selectedIndex == 2
              ? const ProfilePage()
              : SafeArea(
                  child: RefreshIndicator(
                    color: crimsonRed,
                    onRefresh: () async {
                      ref.invalidate(bengkelListProvider);
                    },
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: _LandingSection(
                            onFindWorkshop: () {
                              setState(() => _selectedIndex = 1);
                            },
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _HeroBand(
                            onFindWorkshop: () {
                              setState(() => _selectedIndex = 1);
                            },
                            onAddWorkshop: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const BengkelRegistrationPage(),
                                ),
                              );
                            },
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _HowItWorksSection(
                            onFindWorkshop: () {
                              setState(() => _selectedIndex = 1);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: crimsonRed.withValues(alpha: 0.16),
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
              (states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    color: crimsonRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  );
                }

                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return const TextStyle(
                    color: crimsonRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  );
                }

                return const TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                );
              },
            ),
            iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
              (states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(
                    color: crimsonRed,
                    size: 27,
                  );
                }

                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return const IconThemeData(
                    color: crimsonRed,
                    size: 26,
                  );
                }

                return const IconThemeData(
                  color: Color(0xFF9CA3AF),
                  size: 24,
                );
              },
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          height: 72,
          elevation: 14,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          indicatorColor: crimsonRed.withValues(alpha: 0.16),
          animationDuration: const Duration(milliseconds: 350),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded),
              label: 'Cari Bengkel',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingSection extends StatelessWidget {
  final VoidCallback onFindWorkshop;

  const _LandingSection({
    required this.onFindWorkshop,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 700;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: isMobile ? 620 : 720,
      ),
      decoration: const BoxDecoration(
        color: crimsonRed,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.12),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _LandingGridPainter(),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 24 : 48,
                vertical: 48,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/urbeng_logo.png',
                      height: isMobile ? 100 : 210,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) {
                        return _FallbackLogo(
                          size: isMobile ? 92 : 180,
                          textSize: isMobile ? 34 : 62,
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: EdgeInsets.all(isMobile ? 18 : 28),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Text(
                        'UrBeng (Urgensi Bengkel) hadir sebagai solusi inovatif berbasis Sistem Informasi Geografis (SIG) yang dirancang khusus untuk membantu pengendara di Kota Medan menemukan bengkel kendaraan terdekat secara cepat, akurat, dan real-time. Dengan teknologi pemetaan interaktif, lokasi GPS, informasi jam operasional, jenis layanan, rating, ulasan pengguna, WhatsApp langsung, dan sistem verifikasi bengkel, UrBeng memastikan setiap kendala kendaraan di perjalanan dapat teratasi dengan lebih cepat dan efisien.',
                        textAlign:
                            isMobile ? TextAlign.left : TextAlign.justify,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 13 : 15,
                          height: 1.8,
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: onFindWorkshop,
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Mulai Cari Bengkel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: crimsonRed,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBand extends ConsumerWidget {
  final VoidCallback onFindWorkshop;
  final VoidCallback onAddWorkshop;

  const _HeroBand({
    required this.onFindWorkshop,
    required this.onAddWorkshop,
  });

  static const Color border = _HomePageState.border;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bengkelState = ref.watch(bengkelListProvider);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: border),
          bottom: BorderSide(color: border),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 54,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth >= 900;

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _HeroCopy(
                          onFindWorkshop: onFindWorkshop,
                          onAddWorkshop: onAddWorkshop,
                        ),
                      ),
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 5,
                        child: bengkelState.when(
                          loading: () => const _HeroPanelLoading(),
                          error: (error, stackTrace) {
                            return _HeroPanelError(
                              message: error.toString(),
                              onRetry: () {
                                ref.invalidate(bengkelListProvider);
                              },
                            );
                          },
                          data: (bengkelList) {
                            return _HeroStatsPanel(
                              bengkelList: bengkelList,
                              onOpenDetail: (bengkel) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BengkelDetailPage(
                                      bengkel: bengkel,
                                    ),
                                  ),
                                );
                              },
                              onSeeRecommendation: onFindWorkshop,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroCopy(
                      onFindWorkshop: onFindWorkshop,
                      onAddWorkshop: onAddWorkshop,
                    ),
                    const SizedBox(height: 28),
                    bengkelState.when(
                      loading: () => const _HeroPanelLoading(),
                      error: (error, stackTrace) {
                        return _HeroPanelError(
                          message: error.toString(),
                          onRetry: () {
                            ref.invalidate(bengkelListProvider);
                          },
                        );
                      },
                      data: (bengkelList) {
                        return _HeroStatsPanel(
                          bengkelList: bengkelList,
                          onOpenDetail: (bengkel) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BengkelDetailPage(
                                  bengkel: bengkel,
                                ),
                              ),
                            );
                          },
                          onSeeRecommendation: onFindWorkshop,
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  final VoidCallback onFindWorkshop;
  final VoidCallback onAddWorkshop;

  const _HeroCopy({
    required this.onFindWorkshop,
    required this.onAddWorkshop,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color muted = _HomePageState.muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'REALTIME WORKSHOP FINDER',
          style: TextStyle(
            color: crimsonRed,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Temukan bengkel terdekat dan lihat jalur tercepat dari lokasimu saat ini.',
          style: TextStyle(
            color: crimsonRed,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            height: 1.16,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'BengkelUrgent membantu pengguna menemukan bengkel terverifikasi, melihat rute di peta, dan menghubungi bengkel terdekat dengan data yang sudah tersusun rapi.',
          style: TextStyle(
            color: muted,
            fontSize: 17,
            height: 1.65,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onFindWorkshop,
                icon: const Icon(Icons.map_rounded),
                label: const Text('Cari Bengkel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: crimsonRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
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
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onAddWorkshop,
                icon: const Icon(Icons.add_business_rounded),
                label: const Text('Tambahkan Bengkel'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: crimsonRed,
                  side: const BorderSide(
                    color: crimsonRed,
                    width: 1.3,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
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
          ],
        ),
      ],
    );
  }
}

class _HeroStatsPanel extends StatelessWidget {
  final List<dynamic> bengkelList;
  final void Function(dynamic bengkel) onOpenDetail;
  final VoidCallback onSeeRecommendation;

  const _HeroStatsPanel({
    required this.bengkelList,
    required this.onOpenDetail,
    required this.onSeeRecommendation,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color crimsonLight = _HomePageState.crimsonLight;
  static const Color crimsonBorder = _HomePageState.crimsonBorder;
  static const Color muted = _HomePageState.muted;

  @override
  Widget build(BuildContext context) {
    final totalBengkel = bengkelList.length;

    final verifiedBengkel = bengkelList.where((item) {
      try {
        return item.terverifikasi == true;
      } catch (_) {
        return true;
      }
    }).length;

    final pendingBengkel = totalBengkel - verifiedBengkel;

    final double averageRating = bengkelList.isEmpty
        ? 0
        : bengkelList
                .map<double>((item) {
                  try {
                    return (item.rating as num).toDouble();
                  } catch (_) {
                    return 0;
                  }
                })
                .fold<double>(0, (a, b) => a + b) /
            bengkelList.length;

    final featured = [...bengkelList];

    featured.sort((a, b) {
      final double ratingA = (a.rating as num?)?.toDouble() ?? 0;
      final double ratingB = (b.rating as num?)?.toDouble() ?? 0;
      return ratingB.compareTo(ratingA);
    });

    final featuredList = featured.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: crimsonLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: crimsonBorder),
        boxShadow: [
          BoxShadow(
            color: crimsonRed.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatBox(
                label: 'Total bengkel',
                value: '$totalBengkel',
              ),
              _StatBox(
                label: 'Terverifikasi',
                value: '$verifiedBengkel',
              ),
              _StatBox(
                label: 'Menunggu verifikasi',
                value: '$pendingBengkel',
              ),
              _StatBox(
                label: 'Rata-rata rating',
                value: averageRating.toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Bengkel unggulan',
                  style: TextStyle(
                    color: crimsonRed,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSeeRecommendation,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat rekomendasi',
                      style: TextStyle(
                        color: crimsonRed,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: crimsonRed,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (featuredList.isEmpty)
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Belum ada data bengkel. Sambungkan API atau database untuk menampilkan data.',
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            )
          else
            Column(
              children: featuredList.map((bengkel) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FeaturedWorkshopItem(
                    bengkel: bengkel,
                    onTap: () => onOpenDetail(bengkel),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({
    required this.label,
    required this.value,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color crimsonBorder = _HomePageState.crimsonBorder;
  static const Color muted = _HomePageState.muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: crimsonBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: crimsonRed,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedWorkshopItem extends StatelessWidget {
  final dynamic bengkel;
  final VoidCallback onTap;

  const _FeaturedWorkshopItem({
    required this.bengkel,
    required this.onTap,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color crimsonBorder = _HomePageState.crimsonBorder;
  static const Color ink = _HomePageState.ink;
  static const Color muted = _HomePageState.muted;

  @override
  Widget build(BuildContext context) {
    final String nama = bengkel.nama ?? '-';
    final String alamat = bengkel.alamat ?? '-';
    final String kecamatan = bengkel.kecamatan ?? '-';
    final String kategori = bengkel.kategori ?? '-';
    final double rating = (bengkel.rating as num?)?.toDouble() ?? 0;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: crimsonBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$alamat, $kecamatan',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: crimsonRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '⭐ ${rating.toStringAsFixed(1)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    kategori,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: crimsonRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPanelLoading extends StatelessWidget {
  const _HeroPanelLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _HomePageState.crimsonLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _HomePageState.crimsonBorder),
      ),
      child: const Center(
        child: AppLoadingWidget(
          message: 'Memuat data bengkel...',
        ),
      ),
    );
  }
}

class _HeroPanelError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _HeroPanelError({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _HomePageState.crimsonLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _HomePageState.crimsonBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: _HomePageState.crimsonRed,
            size: 42,
          ),
          const SizedBox(height: 12),
          const Text(
            'Gagal memuat data',
            style: TextStyle(
              color: _HomePageState.ink,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _HomePageState.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: _HomePageState.crimsonRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  final VoidCallback onFindWorkshop;

  const _HowItWorksSection({
    required this.onFindWorkshop,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color crimsonDark = _HomePageState.crimsonDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFC92222),
            crimsonDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 56,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'HOW IT WORKS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Alur utama aplikasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Fokusnya tetap sederhana: ambil lokasi realtime, cari bengkel terverifikasi, lalu ikuti jalur tercepat di peta.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 34),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isWide = constraints.maxWidth >= 820;

                  final cards = [
                    const _FlowCard(
                      icon: Icons.location_on_rounded,
                      title: '1. Ambil lokasi saat ini',
                      description:
                          'Aplikasi membaca posisi realtime pengguna dan meletakkannya di peta.',
                    ),
                    const _FlowCard(
                      icon: Icons.search_rounded,
                      title: '2. Cari bengkel terdekat',
                      description:
                          'Data bengkel diurutkan berdasarkan radius, jarak, dan rating agar cepat dipilih.',
                    ),
                    const _FlowCard(
                      icon: Icons.verified_user_rounded,
                      title: '3. Admin verifikasi data',
                      description:
                          'Pengajuan bengkel baru tidak langsung tampil ke publik sebelum diverifikasi.',
                    ),
                  ];

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 18),
                        Expanded(child: cards[1]),
                        const SizedBox(width: 18),
                        Expanded(child: cards[2]),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      cards[0],
                      const SizedBox(height: 16),
                      cards[1],
                      const SizedBox(height: 16),
                      cards[2],
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),
              Center(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: onFindWorkshop,
                    icon: const Icon(Icons.near_me_rounded),
                    label: const Text('Cari Bengkel Sekarang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: crimsonRed,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlowCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FlowCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  static const Color crimsonRed = _HomePageState.crimsonRed;
  static const Color ink = _HomePageState.ink;
  static const Color muted = _HomePageState.muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 230,
      ),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1F2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: crimsonRed,
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackLogo extends StatelessWidget {
  final double size;
  final double textSize;

  const _FallbackLogo({
    required this.size,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        'U',
        style: TextStyle(
          color: Colors.white,
          fontSize: textSize,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _LandingGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 44;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}