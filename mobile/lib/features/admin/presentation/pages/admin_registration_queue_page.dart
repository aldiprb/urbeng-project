import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

// Model internal sederhana untuk menampung data pendaftaran [cite: 98]
class PendaftaranModel {
  final int id;
  final String namaBengkel;
  final String pengusul;
  final String alamat;
  final String kecamatan;
  final String jenis;
  final String jamOperasional;
  final String status; // 'pending', 'disetujui', 'ditolak'

  PendaftaranModel({
    required this.id,
    required this.namaBengkel,
    required this.pengusul,
    required this.alamat,
    required this.kecamatan,
    required this.jenis,
    required this.jamOperasional,
    required this.status,
  });
}

// Provider Mock untuk data antrean
final registrationQueueProvider = StateProvider<List<PendaftaranModel>>((ref) {
  return [
    PendaftaranModel(
      id: 101,
      namaBengkel: 'Bengkel Maju Jaya',
      pengusul: 'Budi Saputra',
      alamat: 'Jl. Jamin Ginting No. 45',
      kecamatan: 'Medan Baru',
      jenis: 'Bengkel Umum Motor',
      jamOperasional: '08:00 - 18:00',
      status: 'pending',
    ),
    PendaftaranModel(
      id: 102,
      namaBengkel: 'Tambal Ban Pro',
      pengusul: 'Siti Aminah',
      alamat: 'Jl. Setia Budi No. 12',
      kecamatan: 'Medan Selayang',
      jenis: 'Tambal Ban',
      jamOperasional: '24 Jam',
      status: 'pending',
    ),
  ];
});

class AdminRegistrationQueuePage extends ConsumerStatefulWidget {
  const AdminRegistrationQueuePage({super.key});

  @override
  ConsumerState<AdminRegistrationQueuePage> createState() => _AdminRegistrationQueuePageState();
}

class _AdminRegistrationQueuePageState extends ConsumerState<AdminRegistrationQueuePage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // Fungsi untuk memproses persetujuan/penolakan [cite: 62]
  Future<void> _processAction(int id, bool approve) async {
    setState(() => _isProcessing = true);
    
    // Simulasi API call ke CodeIgniter 4
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      ref.read(registrationQueueProvider.notifier).update((state) {
        return state.where((item) => item.id != id).toList();
      });
      
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approve ? 'Pendaftaran Disetujui!' : 'Pendaftaran Ditolak.'),
          backgroundColor: approve ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary; // Crimson Red
    final queue = ref.watch(registrationQueueProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrean Pendaftaran', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          tabs: const [
            Tab(text: 'Masuk (Pending)'),
            Tab(text: 'Riwayat'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Daftar Antrean Pending
              _buildQueueList(queue, theme),
              // Tab 2: Riwayat (Placeholder)
              const Center(child: Text('Riwayat pendaftaran akan muncul di sini.')),
            ],
          ),
          if (_isProcessing)
            const AppLoadingWidget(isFullScreen: true, message: 'Memperbarui status pendaftaran...'),
        ],
      ),
    );
  }

  Widget _buildQueueList(List<PendaftaranModel> items, ThemeData theme) {
    if (items.isEmpty) {
      return const Center(child: Text('Tidak ada antrean pendaftaran baru.'));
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
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Icon(Icons.storefront_rounded, color: theme.colorScheme.primary),
            ),
            title: Text(item.namaBengkel, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Oleh: ${item.pengusul} • ${item.kecamatan}', style: const TextStyle(fontSize: 12)),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    _buildDetailRow('Alamat', item.alamat),
                    _buildDetailRow('Jenis', item.jenis),
                    _buildDetailRow('Jam Ops', item.jamOperasional),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _processAction(item.id, false),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                            child: const Text('TOLAK'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _processAction(item.id, true),
                            child: const Text('SETUJUI'),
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