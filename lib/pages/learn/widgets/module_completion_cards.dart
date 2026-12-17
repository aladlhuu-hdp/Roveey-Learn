import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ModuleCompletionStatsCard extends StatelessWidget {
  const ModuleCompletionStatsCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
  });

  final int completedCount;
  final int totalCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  '$completedCount / $totalCount',
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'MODUL SELESAI',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 38, color: AppColors.line),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'PROGRES JALUR',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 38, color: AppColors.line),
          const Expanded(
            child: Column(
              children: <Widget>[
                Icon(Icons.cloud_done_rounded, color: AppColors.forest, size: 24),
                SizedBox(height: 3),
                Text(
                  'TERSIMPAN',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NextModulePreviewCard extends StatelessWidget {
  const NextModulePreviewCard({
    super.key,
    required this.nextModuleTitle,
  });

  final String? nextModuleTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.seaMist,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.tune_rounded, color: AppColors.forest, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'LANGKAH BERIKUTNYA',
                  style: TextStyle(
                    color: AppColors.forest,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  nextModuleTitle == null
                      ? 'Kamu telah mencapai modul terakhir.'
                      : 'Berikutnya: $nextModuleTitle',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Lanjutkan belajar dari tab Belajar.',
                  style: TextStyle(color: AppColors.muted, fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
