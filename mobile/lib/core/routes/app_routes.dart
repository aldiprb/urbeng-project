import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static const String bengkelList = '/bengkel';
  static const String bengkelDetail = '/bengkel/detail';
  static const String reviewForm = '/reviews/form';
  static const String reportForm = '/reports/form';
  static const String bengkelRegistration = '/registration/new';

  static const String adminDashboard = '/admin';
  static const String adminRegistrationQueue = '/admin/registrations';
  static const String adminReports = '/admin/reports';
  static const String adminReviews = '/admin/reviews';
  static const String adminSurvey = '/admin/surveys';
  static const String adminMaintenance = '/admin/maintenance';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.appName,
            subtitle: AppStrings.initializing,
            icon: Icons.location_searching_rounded,
          ),
        );
      case login:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.loginTitle,
            subtitle: AppStrings.loginSubtitle,
            icon: Icons.lock_open_rounded,
          ),
        );
      case register:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.registerTitle,
            subtitle: AppStrings.registerSubtitle,
            icon: Icons.person_add_alt_1_rounded,
          ),
        );
      case home:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.homeTitle,
            subtitle: AppStrings.loadingBengkel,
            icon: Icons.map_rounded,
          ),
        );
      case bengkelList:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.listSection,
            subtitle: AppStrings.loadingBengkel,
            icon: Icons.garage_rounded,
          ),
        );
      case bengkelDetail:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.bengkelDetailTitle,
            subtitle: AppStrings.routePlaceholder,
            icon: Icons.build_circle_rounded,
          ),
        );
      case reviewForm:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.reviewTitle,
            subtitle: AppStrings.reviewHint,
            icon: Icons.star_rounded,
          ),
        );
      case reportForm:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.reportTitle,
            subtitle: AppStrings.reportSubtitle,
            icon: Icons.flag_rounded,
          ),
        );
      case bengkelRegistration:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.registrationTitle,
            subtitle: AppStrings.registrationSubtitle,
            icon: Icons.add_business_rounded,
          ),
        );
      case adminDashboard:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminDashboardTitle,
            subtitle: AppStrings.appTagline,
            icon: Icons.dashboard_customize_rounded,
          ),
        );
      case adminRegistrationQueue:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminRegistrationQueue,
            subtitle: AppStrings.registrationSubtitle,
            icon: Icons.inventory_2_rounded,
          ),
        );
      case adminReports:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminReports,
            subtitle: AppStrings.reportSubtitle,
            icon: Icons.report_problem_rounded,
          ),
        );
      case adminReviews:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminReviews,
            subtitle: AppStrings.reviewHint,
            icon: Icons.rate_review_rounded,
          ),
        );
      case adminSurvey:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminSurvey,
            subtitle: 'Catat hasil survey lapangan secara terstruktur.',
            icon: Icons.fact_check_rounded,
          ),
        );
      case adminMaintenance:
        return _pageRoute(
          settings,
          const _RoutePlaceholderPage(
            title: AppStrings.adminMaintenance,
            subtitle: 'Pantau stabilitas layanan dan kesiapan sistem.',
            icon: Icons.settings_suggest_rounded,
          ),
        );
      default:
        return _pageRoute(
          settings,
          _RoutePlaceholderPage(
            title: 'Halaman Tidak Ditemukan',
            subtitle: 'Rute ${settings.name ?? 'unknown'} belum tersedia.',
            icon: Icons.explore_off_rounded,
          ),
        );
    }
  }

  static MaterialPageRoute<dynamic> _pageRoute(
    RouteSettings settings,
    Widget page,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => page,
      settings: settings,
    );
  }
}

class _RoutePlaceholderPage extends StatelessWidget {
  const _RoutePlaceholderPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.32),
                  ),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 34,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium,
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Route siap dipakai. Sambungkan halaman final pada fitur terkait.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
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
