import 'package:flutter/material.dart';

class AppLoadingWidget extends StatelessWidget {
  /// Pesan teks opsional yang muncul di bawah indikator loading.
  final String? message;

  /// Jika true, loading akan membungkus layarnya dengan warna gelap semi-transparan.
  /// Sangat cocok untuk proses blocking seperti saat Login atau Submit Form.
  final bool isFullScreen;

  const AppLoadingWidget({
    super.key,
    this.message,
    this.isFullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Konten utama: Indikator putar (dan teks jika ada)
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // CircularProgressIndicator otomatis mengambil warna dari progressIndicatorTheme (Crimson Red)
        const CircularProgressIndicator(),
        
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    // Jika mode full screen (overlay), tampilkan dengan latar belakang redup dan kotak surface
    if (isFullScreen) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black.withValues(alpha: 0.6), // Efek redup di latar belakang
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface, // Warna Deep Grey/Charcoal
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: content,
        ),
      );
    }

    // Jika tidak full screen, cukup tampilkan di tengah (misal untuk inisialisasi halaman map)
    return Center(
      child: content,
    );
  }
}