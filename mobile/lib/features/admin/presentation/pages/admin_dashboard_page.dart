import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_maintenance_page.dart';
import 'admin_registration_queue_page.dart';
import 'admin_report_page.dart';
import 'admin_review_page.dart';
import 'admin_survey_page.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary; // Crimson Red

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BAGIAN STATISTIK (Ringkasan PostGIS & Sistem) ---
            Text(
              'Statistik Sistem',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _StatCard(
                  label: 'Total Bengkel',
                  value: '142',
                  icon: Icons.store_rounded,
                  color: Colors.blue,
                ),
                _StatCard(
                  label: 'Pendaftaran',
                  value: '12',
                  icon: Icons.pending_actions_rounded,
                  color: primaryColor,
                  isAlert: true,
                ),
                _StatCard(
                  label: 'Laporan Masuk',
                  value: '5',
                  icon: Icons.report_problem_rounded,
                  color: Colors.orange,
                ),
                _StatCard(
                  label: 'User Aktif',
                  value: '1.2k',
                  icon: Icons.people_alt_rounded,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- MENU MANAJEMEN ADMIN ---
            Text(
              'Menu Manajemen',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _AdminMenuTile(
              icon: Icons.assignment_turned_in_rounded,
              title: 'Antrean Pendaftaran',
              subtitle: 'Review & verifikasi bengkel baru dari user',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminRegistrationQueuePage()),
                );
              },
            ),
            _AdminMenuTile(
              icon: Icons.warning_amber_rounded,
              title: 'Laporan Masalah',
              subtitle: 'Tindak lanjuti laporan info tidak akurat/tutup',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminReportPage()),
                );
              },
            ),
            _AdminMenuTile(
              icon: Icons.rate_review_rounded,
              title: 'Moderasi Ulasan',
              subtitle: 'Kelola ulasan dan rating dari pengguna',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminReviewPage()),
                );
              },
            ),
            _AdminMenuTile(
              icon: Icons.edit_location_alt_rounded,
              title: 'Survey Lapangan',
              subtitle: 'Jadwalkan dan input hasil survey fisik',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminSurveyPage()),
                );
              },
            ),
            _AdminMenuTile(
              icon: Icons.settings_applications_rounded,
              title: 'Maintenance Sistem',
              subtitle: 'Manajemen user, backup data, & log',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminMaintenancePage()),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// Widget Helper untuk Kartu Statistik
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isAlert;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: isAlert ? Border.all(color: color.withOpacity(0.5), width: 2) : Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget Helper untuk ListTile Menu Admin
class _AdminMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminMenuTile({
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
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white24),
      ),
    );
  }
}