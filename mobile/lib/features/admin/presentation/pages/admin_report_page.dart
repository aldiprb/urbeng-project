import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

// Model internal sederhana untuk menampung data laporan
class ReportModel {
  final int id;
  final String namaBengkel;
  final String pelapor;
  final String kategori;
  final String deskripsi;
  final String tanggal;
  final String status; // 'pending', 'selesai', 'diabaikan'

  ReportModel({
    required this.id,
    required this.namaBengkel,
    required this.pelapor,
    required this.kategori,
    required this.deskripsi,
    required this.tanggal,
    required this.status,
  });
}

// Provider Mock untuk data laporan
final reportListProvider = StateProvider<List<ReportModel>>((ref) {
  return [
    ReportModel(
      id: 201,
      namaBengkel: 'Tambal Ban Kilat Pak Ucok',
      pelapor: 'Andi S.',
      kategori: 'Bengkel Sudah Tutup',
      deskripsi: 'Saya ke lokasi kemarin malam, tempatnya sudah jadi minimarket.',
      tanggal: '15 Apr 2026',
      status: 'pending',
    ),
    ReportModel(
      id: 202,
      namaBengkel: 'AutoFit Prima Mobil',
      pelapor: 'Citra',
      kategori: 'Informasi Tidak Akurat',
      deskripsi: 'Jam tutupnya salah, tertulis jam 17:00 padahal jam 16:00 sudah tutup.',
      tanggal: '16 Apr 2026',
      status: 'pending',
    ),
  ];
});

class AdminReportPage extends ConsumerStatefulWidget {
  const AdminReportPage({super.key});

  @override
  ConsumerState<AdminReportPage> createState() => _AdminReportPageState();
}

class _AdminReportPageState extends ConsumerState<AdminReportPage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // Fungsi untuk memproses laporan (Abaikan atau Tindak Lanjuti)
  Future<void> _processReport(int id, bool isResolved) async {
    setState(() => _isProcessing = true);
    
    // Simulasi delay API ke server
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      // Menghapus item dari daftar 'pending'
      ref.read(reportListProvider.notifier).update((state) {
        return state.where((item) => item.id != id).toList();
      });
      
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isResolved 
              ? 'Laporan ditindaklanjuti & status bengkel diperbarui.' 
              : 'Laporan diabaikan.'),
          backgroundColor: isResolved ? Colors.green : Colors.grey[700],
        ),
      );
    }
  }

  // Dialog konfirmasi untuk aksi destruktif (seperti suspend bengkel)
  void _showActionDialog(ReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('Tindak Lanjuti Laporan'),
        content: Text(
          'Pilih tindakan untuk bengkel "${report.namaBengkel}":\n\n'
          '• Suspend: Menyembunyikan bengkel dari peta.\n'
          '• Edit Info: Mengubah data bengkel sesuai laporan.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _processReport(report.id, true); // Proses edit info
            },
            child: const Text('Edit Info', style: TextStyle(color: Colors.blue)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context);
              _processReport(report.id, true); // Proses suspend
            },
            child: const Text('Suspend Bengkel', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary; // Crimson Red
    final reports = ref.watch(reportListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Masalah', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          tabs: const [
            Tab(text: 'Menunggu Tindakan'),
            Tab(text: 'Selesai'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Daftar Laporan Masuk
              _buildReportList(reports, theme),
              // Tab 2: Laporan Selesai (Placeholder)
              const Center(child: Text('Riwayat laporan akan muncul di sini.')),
            ],
          ),
          
          if (_isProcessing)
            const AppLoadingWidget(
              isFullScreen: true, 
              message: 'Memproses tindakan...',
            ),
        ],
      ),
    );
  }

  Widget _buildReportList(List<ReportModel> items, ThemeData theme) {
    if (items.isEmpty) {
      return const Center(child: Text('Tidak ada laporan baru.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange.withOpacity(0.15),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            ),
            title: Text(item.namaBengkel, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.kategori, style: const TextStyle(fontSize: 12, color: Colors.orange)),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    _buildDetailRow('Pelapor', item.pelapor),
                    _buildDetailRow('Tanggal', item.tanggal),
                    const SizedBox(height: 8),
                    const Text('Deskripsi:', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(item.deskripsi, style: const TextStyle(fontSize: 13, height: 1.4)),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _processReport(item.id, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white70,
                              side: const BorderSide(color: Colors.white24),
                            ),
                            child: const Text('ABAIKAN'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showActionDialog(item),
                            style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary),
                            child: const Text('TINDAK LANJUTI'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}