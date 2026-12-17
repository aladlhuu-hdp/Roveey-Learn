import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import 'progress_cards.dart';

class AchievementsGrid extends StatelessWidget {
  const AchievementsGrid({
    super.key,
    required this.exploredCount,
    required this.quizScore,
    required this.completedCount,
    required this.totalModules,
  });

  final int exploredCount;
  final int? quizScore;
  final int completedCount;
  final int totalModules;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: BadgeCard(
                title: 'Tunas Penjelajah',
                desc: 'Buka objek ekosistem',
                icon: Icons.spa_rounded,
                unlocked: exploredCount > 0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BadgeCard(
                title: 'Penjaga Pesisir',
                desc: 'Temukan 5 objek',
                icon: Icons.explore_rounded,
                unlocked: exploredCount >= 5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: BadgeCard(
                title: 'Ahli Mangrove',
                desc: 'Nilai kuis minimal ${AppConstants.quizPassingScore}%',
                icon: Icons.menu_book_rounded,
                unlocked: (quizScore ?? 0) >= AppConstants.quizPassingScore,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BadgeCard(
                title: 'Perawat Mangrove',
                desc: 'Selesaikan 5 modul',
                icon: Icons.verified_user_rounded,
                unlocked: completedCount == totalModules,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
