import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/learning_module.dart';
import 'widgets/module_completion_cards.dart';

class ModuleCompletionScreen extends StatelessWidget {
  const ModuleCompletionScreen({
    super.key,
    required this.module,
    required this.completedCount,
    this.totalModules = 5,
    required this.nextModuleTitle,
  });

  final LearningModule module;
  final int completedCount;
  final int totalModules;
  final String? nextModuleTitle;

  @override
  Widget build(BuildContext context) {
    final effectiveTotal = totalModules > 0 ? totalModules : defaultLearningModules.length;
    final progress = (completedCount / effectiveTotal).clamp(0.0, 1.0);
    return Scaffold(
      backgroundColor: AppColors.sand,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('Modul selesai',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: <Widget>[
            const SizedBox(height: 14),
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.seaMist,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.forest, size: 44),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.seaMist,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Text(
                  'MATERI SELESAI',
                  style: TextStyle(
                    color: AppColors.forest,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(module.title,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text(
              'Pemahamanmu bertambah. Progres belajar telah tersimpan ke sistem.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5),
            ),
            const SizedBox(height: 22),
            ModuleCompletionStatsCard(
              completedCount: completedCount,
              totalCount: effectiveTotal,
              progress: progress,
            ),
            const SizedBox(height: 17),
            NextModulePreviewCard(nextModuleTitle: nextModuleTitle),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Lanjutkan belajar'),
              ),
            ),
            const SizedBox(height: 5),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kembali ke materi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
