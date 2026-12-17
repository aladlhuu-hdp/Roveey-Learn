import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class QuizLoadingView extends StatelessWidget {
  const QuizLoadingView({
    super.key,
    required this.appBarTitle,
  });

  final String appBarTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(color: AppColors.forest),
            SizedBox(height: 16),
            Text('Memuat bank soal dari server...'),
          ],
        ),
      ),
    );
  }
}

class QuizErrorView extends StatelessWidget {
  const QuizErrorView({
    super.key,
    required this.appBarTitle,
    required this.errorMessage,
    required this.onRetry,
  });

  final String appBarTitle;
  final String errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline_rounded, color: AppColors.errorDark, size: 48),
              const SizedBox(height: 16),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizEmptyView extends StatelessWidget {
  const QuizEmptyView({
    super.key,
    required this.appBarTitle,
    required this.isPreTest,
    required this.onBack,
  });

  final String appBarTitle;
  final bool isPreTest;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.info_outline_rounded, color: AppColors.forest, size: 48),
              const SizedBox(height: 16),
              Text(
                isPreTest ? 'Pre-test Belum Tersedia' : 'Kuis Belum Tersedia',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                isPreTest
                    ? 'Bank soal untuk pre-test belum tersedia di server. Anda dapat langsung mempelajari materi modul.'
                    : 'Bank soal untuk evaluasi ini belum tersedia di server.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onBack,
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizSubmittingBody extends StatelessWidget {
  const QuizSubmittingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(color: AppColors.forest),
          SizedBox(height: 16),
          Text('Menilai jawaban di server...'),
        ],
      ),
    );
  }
}
