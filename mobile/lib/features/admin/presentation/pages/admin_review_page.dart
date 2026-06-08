import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

// Model internal untuk data Ulasan/Review
class ReviewModerationModel {
  final int id;
  final String namaBengkel;
  final String reviewer;
  final int rating;
  final String ulasan;
  final String tanggal;
  final String status; // 'pending', 'disetujui', 'ditolak'

  ReviewModerationModel({
    required this.id,
    required this.namaBengkel,
    required this.reviewer,
    required this.rating,
    required this.ulasan,
    required this.tanggal,
    required this.status,
  });
}

// Provider Mock untuk daftar ulasan yang masuk
final reviewListProvider = StateProvider<List<ReviewModerationModel>>((ref) {
  return [
    ReviewModerationModel(
      id: 301,
      namaBengkel: 'Bengkel Motor Sinar Jaya',
      reviewer: 'Rizky',
      rating: 5,
      ulasan: 'Pelayanannya sangat cepat dan mekaniknya ramah. Harganya juga transparan tidak ada yang ditutupi.',
      tanggal: '18 Apr 2026',
      status: 'pending',
    ),
    ReviewModerationModel(
      id: 302,
      namaBengkel: 'Tambal Ban Kilat Pak Ucok',
      reviewer: 'Anonim',
      rating: 1,
      ulasan: 'Penipu!!! Jangan pernah ke sini, ban saya malah makin bocor dan disuruh ganti ban dalam dengan harga mahal.',
      tanggal: '18 Apr 2026',
      status: 'pending',
    ),
  ];
});

class AdminReviewPage extends ConsumerStatefulWidget {
  const AdminReviewPage({super.key});

  @override
  ConsumerState<AdminReviewPage> createState() => _AdminReviewPageState();
}

class _AdminReviewPageState extends ConsumerState<AdminReviewPage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // Fungsi memproses ulasan (Setujui untuk tampil, atau Tolak/Hapus)
  Future<void> _processReview(int id, bool isApproved) async {
    setState(() => _isProcessing = true);
    
    // Simulasi delay API
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      ref.read(reviewListProvider.notifier).update((state) {
        return state.where((item) => item.id != id).toList();
      });
      
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isApproved 
              ? 'Ulasan disetujui dan dipublikasikan.' 
              : 'Ulasan ditolak dan dihapus.'),
          backgroundColor: isApproved ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary; // Crimson Red
    final reviews = ref.watch(reviewListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moderasi Ulasan', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          tabs: const [
            Tab(text: 'Menunggu Moderasi'),
            Tab(text: 'Riwayat Ulasan'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Menunggu Moderasi
              _buildReviewList(reviews, theme),
              // Tab 2: Riwayat (Placeholder)
              const Center(child: Text('Riwayat moderasi ulasan akan muncul di sini.')),
            ],
          ),

          // Loading Overlay
          if (_isProcessing)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Memperbarui status ulasan...',
            ),
        ],
      ),
    );
  }

  Widget _buildReviewList(List<ReviewModerationModel> items, ThemeData theme) {
    if (items.isEmpty) {
      return const Center(child: Text('Tidak ada ulasan baru yang perlu dimoderasi.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.namaBengkel,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(item.tanggal, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person_rounded, size: 16, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(item.reviewer, style: const TextStyle(color: Colors.white70)),
                    const Spacer(),
                    // Bintang Rating
                    Row(
                      children: List.generate(5, (starIndex) {
                        return Icon(
                          starIndex < item.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: starIndex < item.rating ? Colors.amber : Colors.white24,
                          size: 18,
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '"${item.ulasan}"',
                    style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _processReview(item.id, false),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('TOLAK'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _processReview(item.id, true),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('SETUJUI'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}