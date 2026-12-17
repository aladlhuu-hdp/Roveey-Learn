import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class HomeHeaderBar extends StatelessWidget {
  const HomeHeaderBar({
    super.key,
    required this.completedCount,
    required this.effectiveTotal,
    required this.isGuest,
    required this.firstName,
    required this.onAccount,
  });

  final int completedCount;
  final int effectiveTotal;
  final bool isGuest;
  final String? firstName;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.spa_rounded, color: AppColors.accentMint, size: 27),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'ROOVEYLEARN',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  letterSpacing: 0.4,
                  color: AppColors.forestDeep,
                ),
              ),
              Text(
                'BELAJAR UNTUK PESISIR',
                style: TextStyle(
                  fontSize: 9,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.cardOutline),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.check_circle_rounded, color: AppColors.forest, size: 16),
              const SizedBox(width: 5),
              Text(
                '$completedCount/$effectiveTotal Modul',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Profil',
          onPressed: onAccount,
          visualDensity: VisualDensity.compact,
          icon: isGuest
              ? const Icon(Icons.person_outline_rounded, color: AppColors.forest)
              : CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.surfaceGreen,
                  child: Text(
                    firstName![0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
