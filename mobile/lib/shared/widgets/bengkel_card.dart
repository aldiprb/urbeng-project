import 'package:flutter/material.dart';

class BengkelCard extends StatelessWidget {
  final String nama;
  final String kategori; // Contoh: "Bengkel Resmi", "Tambal Ban"
  final String jarak; // Contoh: "1.2 km"
  final double rating;
  final int totalUlasan;
  final bool isBuka;
  final String? imageUrl;
  final VoidCallback onTap;

  const BengkelCard({
    super.key,
    required this.nama,
    required this.kategori,
    required this.jarak,
    required this.rating,
    required this.totalUlasan,
    required this.isBuka,
    this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary; // Crimson Red

    return Card(
      // CardTheme di app.dart sudah mengatur warna surface dan border radius 20
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BAGIAN KIRI: FOTO BENGKEL ---
            SizedBox(
              width: 110,
              height: 110,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(theme),
                    )
                  : _buildImagePlaceholder(theme),
            ),

            // --- BAGIAN KANAN: INFORMASI BENGKEL ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baris 1: Nama Bengkel & Status Buka/Tutup
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            nama,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(theme),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Baris 2: Kategori Bengkel
                    Text(
                      kategori,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Baris 3: Jarak & Rating
                    Row(
                      children: [
                        // Jarak
                        Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          jarak,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Rating
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Colors.amber, // Warna bintang standar
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' ($totalUlasan)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk foto kosong/gagal dimuat
  Widget _buildImagePlaceholder(ThemeData theme) {
    return Container(
      color: Colors.white.withValues(alpha: 0.05),
      child: Center(
        child: Icon(
          Icons.build_circle_outlined,
          size: 40,
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
    );
  }

  // Widget helper untuk label Buka/Tutup
  Widget _buildStatusBadge(ThemeData theme) {
    final bgColor = isBuka
        ? Colors.green.withValues(alpha: 0.15)
        : theme.colorScheme.error.withValues(alpha: 0.15);
    final textColor = isBuka ? Colors.greenAccent : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isBuka ? 'BUKA' : 'TUTUP',
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w800,
          fontSize: 10,
        ),
      ),
    );
  }
}