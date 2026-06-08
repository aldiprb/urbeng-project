import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/loading_widget.dart';

class AdminMaintenancePage extends ConsumerStatefulWidget {
  const AdminMaintenancePage({super.key});

  @override
  ConsumerState<AdminMaintenancePage> createState() => _AdminMaintenancePageState();
}

class _AdminMaintenancePageState extends ConsumerState<AdminMaintenancePage> {
  bool _isBackingUp = false;

  // Fungsi simulasi backup database sesuai spesifikasi 
  void _handleBackup() async {
    setState(() => _isBackingUp = true);
    
    // Simulasi delay proses backup server
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      setState(() => _isBackingUp = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup Database PostgreSQL Berhasil Disimpan.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Variabel primaryColor telah dihapus dari sini karena tidak digunakan

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Sistem', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // --- SEKSI: DATABASE & BACKUP ---
              _buildSectionHeader(theme, 'Sistem & Data'),
              const SizedBox(height: 12),
              _MaintenanceActionTile(
                icon: Icons.storage_rounded,
                title: 'Backup Database',
                subtitle: 'Ekspor database PostgreSQL ke server backup',
                onTap: _handleBackup,
              ),
              _MaintenanceActionTile(
                icon: Icons.history_rounded,
                title: 'Log Aktivitas',
                subtitle: 'Lihat riwayat audit trail admin & user',
                onTap: () {
                  // TODO: Navigasi ke halaman log
                },
              ),
              const SizedBox(height: 32),

              // --- SEKSI: MANAJEMEN PENGGUNA ---
              _buildSectionHeader(theme, 'Manajemen Akun'),
              const SizedBox(height: 12),
              _MaintenanceActionTile(
                icon: Icons.manage_accounts_rounded,
                title: 'Daftar & Hak Akses User',
                subtitle: 'Reset password, blokir, atau ubah role',
                onTap: () {},
              ),
              _MaintenanceActionTile(
                icon: Icons.file_upload_outlined,
                title: 'Import Massal Bengkel',
                subtitle: 'Unggah data bengkel via file CSV',
                onTap: () {},
              ),
              const SizedBox(height: 32),

              // --- SEKSI: STATISTIK PERFORMA ---
              _buildSectionHeader(theme, 'Analitik Sistem'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    _buildStatRow('Total Pencarian', '1,240 kali'),
                    const Divider(height: 24, color: Colors.white10),
                    _buildStatRow('Bengkel Terpopuler', 'Sinar Jaya Motor'),
                    const Divider(height: 24, color: Colors.white10),
                    _buildStatRow('Uptime Server', '99.9%'),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // --- DANGER ZONE ---
              _buildSectionHeader(theme, 'Zona Bahaya', color: Colors.redAccent),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('BERSIHKAN CACHE SISTEM'),
              ),
            ],
          ),
          
          // Overlay saat proses backup berjalan
          if (_isBackingUp)
            const AppLoadingWidget(
              isFullScreen: true,
              message: 'Menghubungkan ke PostgreSQL...\nSedang melakukan backup data.',
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, {Color? color}) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: color ?? Colors.white70,
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _MaintenanceActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MaintenanceActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.white24),
      ),
    );
  }
}