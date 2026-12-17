import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_error_mapper.dart';

class AppShellLoadingView extends StatelessWidget {
  const AppShellLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(color: AppColors.forest),
            SizedBox(height: 16),
            Text('Memuat data RooveyLearn...'),
          ],
        ),
      ),
    );
  }
}

class AppShellInitErrorView extends StatelessWidget {
  const AppShellInitErrorView({
    super.key,
    required this.isConfigError,
    required this.rawErrorMessage,
    required this.onRetry,
    required this.onContinueAsGuest,
  });

  final bool isConfigError;
  final String rawErrorMessage;
  final VoidCallback onRetry;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.cloud_off_rounded, size: 54, color: AppColors.errorDark),
              const SizedBox(height: 16),
              Text(
                isConfigError ? 'Konfigurasi Belum Lengkap' : 'Kendala Koneksi Server',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                isConfigError
                    ? 'Kredensial Supabase belum dikonfigurasi. Jalankan aplikasi dengan --dart-define-from-file=env.json sesuai panduan README.'
                    : AppErrorMapper.toUserMessage(rawErrorMessage),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: onContinueAsGuest,
                child: const Text('Lanjut Jelajah (Mode Tamu)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppShellBottomNavBar extends StatelessWidget {
  const AppShellBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      backgroundColor: AppColors.paper,
      indicatorColor: AppColors.accentMint.withValues(alpha: 0.16),
      height: 64,
      onDestinationSelected: onDestinationSelected,
      destinations: const <NavigationDestination>[
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore_rounded),
          label: 'Jelajah',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book_rounded),
          label: 'Belajar',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights_rounded),
          label: 'Progres',
        ),
      ],
    );
  }
}
