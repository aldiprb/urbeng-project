import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

// Provider sementara sampai BengkelRepository selesai
final reportSubmitProvider = Provider((ref) {
  throw UnimplementedError('Tunggu sampai ApiClient & BengkelRepository selesai');
});

class ReportFormPage extends ConsumerStatefulWidget {
  final int bengkelId;
  final String namaBengkel;

  const ReportFormPage({
    super.key,
    required this.bengkelId,
    required this.namaBengkel,
  });

  @override
  ConsumerState<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends ConsumerState<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _deskripsiController = TextEditingController();
  
  String? _selectedKategori;
  bool _isSubmitting = false;

  // Daftar kategori sesuai spesifikasi sistem
  final List<String> _kategoriList = [
    'Informasi Tidak Akurat',
    'Bengkel Sudah Tutup',
    'Foto Tidak Sesuai',
    'Ulasan Palsu',
    'Lainnya',
  ];

  @override
  void dispose() {
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _submitLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedKategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih kategori laporan terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // TODO: Panggil BengkelRepository untuk submit laporan
      // final repo = ref.read(reportSubmitProvider);
      // await repo.submitLaporan(
      //   bengkelId: widget.bengkelId,
      //   kategori: _selectedKategori!,
      //   deskripsi: _deskripsiController.text,
      // );

      // Simulasi proses API
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Laporan Terkirim'),
              ],
            ),
            content: const Text(
                'Terima kasih! Laporan Anda telah masuk dan akan segera ditindaklanjuti oleh Admin untuk menjaga kualitas data UrBeng.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Tutup dialog
                  Navigator.of(context).pop(); // Kembali ke halaman detail bengkel
                },
                child: Text('Tutup', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim laporan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lapor Bengkel', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                // Info Bengkel yang dilaporkan
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.storefront_rounded, color: primaryColor, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Melaporkan:',
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
                            ),
                            Text(
                              widget.namaBengkel,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                Text(
                  'Kategori Laporan',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                
                // Dropdown Kategori
                DropdownButtonFormField<String>(
                  value: _selectedKategori,
                  hint: const Text('Pilih masalah yang terjadi'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.report_problem_outlined),
                  ),
                  items: _kategoriList.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() => _selectedKategori = newValue);
                  },
                ),
                const SizedBox(height: 24),

                Text(
                  'Detail Tambahan (Opsional)',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Text Area Deskripsi (Maks 300 Karakter)
                TextFormField(
                  controller: _deskripsiController,
                  maxLines: 5,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'Jelaskan lebih detail masalah yang Anda temukan di bengkel ini...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 40),

                // Tombol Submit
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitLaporan,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('KIRIM LAPORAN'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700, // Warna khusus untuk aksi Lapor
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Loading Overlay
          if (_isSubmitting)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Mengirim laporan Anda...',
            ),
        ],
      ),
    );
  }
}