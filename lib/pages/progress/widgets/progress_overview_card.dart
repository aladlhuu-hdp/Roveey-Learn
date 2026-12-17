import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ProgressOverviewCard extends StatelessWidget {
  const ProgressOverviewCard({
    super.key,
    required this.progress,
    required this.completedCount,
    required this.totalModules,
    required this.exploredCount,
    required this.totalTopics,
  });

  final double progress;
  final int completedCount;
  final int totalModules;
  final int exploredCount;
  final int totalTopics;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'PROGRES PEMBELAJARAN',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.forestDeep,
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '$completedCount dari $totalModules modul',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    completedCount == totalModules ? 'Semua materi selesai' : 'Dalam perjalanan',
                    style: const TextStyle(color: AppColors.muted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: AppColors.accentMint,
              backgroundColor: AppColors.line,
            ),
          ),
          const SizedBox(height: 11),
          Text(
            '$exploredCount dari $totalTopics objek ekosistem ditemukan',
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
