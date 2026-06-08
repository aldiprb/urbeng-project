import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

// Model internal untuk data Survey Lapangan
class SurveyModel {
  final int id;
  final String namaBengkel;
  final String alamat;
  final String surveyor;
  final String tanggalJadwal;
  final String status; // 'terjadwal', 'selesai'

  SurveyModel({
    required this.id,
    required this.namaBengkel,
    required this.alamat,
    required this.surveyor,
    required this.tanggalJadwal,
    required this.status,
  });
}

// Provider Mock untuk daftar jadwal survey
final surveyListProvider = StateProvider<List<SurveyModel>>((ref) {
  return [
    SurveyModel(
      id: 401,
      namaBengkel: 'Motor Sport Service',
      alamat: 'Jl. Dr. Mansyur No. 71, Medan Baru',
      surveyor: 'Tim Alpha',
      tanggalJadwal: '17 Apr 2026',
      status: 'terjadwal',
    ),
    SurveyModel(
      id: 402,
      namaBengkel: 'Bengkel Cat Mobil Abadi',
      alamat: 'Jl. Gatot Subroto Km 5, Medan Petisah',
      surveyor: 'Tim Beta',
      tanggalJadwal: '18 Apr 2026',
      status: 'terjadwal',
    ),
  ];
});

class AdminSurveyPage extends ConsumerStatefulWidget {
  const AdminSurveyPage({super.key});

  @override
  ConsumerState<AdminSurveyPage> createState() => _AdminSurveyPageState();
}

class _AdminSurveyPageState extends ConsumerState<AdminSurveyPage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // Fungsi memproses penyelesaian survey
  Future<void> _processSurveyComplete(int id) async {
    setState(() => _isProcessing = true);
    
    // Simulasi delay update ke PostGIS / CodeIgniter 4
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      ref.read(surveyListProvider.notifier).update((state) {
        return state.where((item) => item.id != id).toList();
      });
      
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Survey selesai. Data spasial bengkel telah diverifikasi!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;
    final surveys = ref.watch(surveyListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Lapangan', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          tabs: const [
            Tab(text: 'Jadwal Aktif'),
            Tab(text: 'Riwayat Survey'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Jadwal Survey Aktif
              _buildSurveyList(surveys, theme),
              // Tab 2: Riwayat Survey
              const Center(child: Text('Riwayat data survey lapangan akan muncul di sini.')),
            ],
          ),

          // Loading Overlay
          if (_isProcessing)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Menyimpan hasil verifikasi koordinat...',
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Form pembuatan jadwal baru segera hadir.')),
          );
        },
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Buat Jadwal'),
      ),
    );
  }

  Widget _buildSurveyList(List<SurveyModel> items, ThemeData theme) {
    if (items.isEmpty) {
      return const Center(child: Text('Tidak ada jadwal survey aktif saat ini.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.edit_location_alt_rounded, color: Colors.blue),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.namaBengkel,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Jadwal: ${item.tanggalJadwal}',
                            style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_rounded, size: 16, color: Colors.white54),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item.alamat, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.badge_rounded, size: 16, color: Colors.white54),
                    const SizedBox(width: 8),
                    Text('Ditugaskan ke: ${item.surveyor}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _processSurveyComplete(item.id),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('SELESAI & INPUT DATA'),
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