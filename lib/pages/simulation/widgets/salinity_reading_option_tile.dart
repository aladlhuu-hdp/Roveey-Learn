import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class SalinityReadingOptionTile extends StatelessWidget {
  const SalinityReadingOptionTile({
    super.key,
    required this.reading,
    required this.selected,
    required this.showCorrectBadge,
    required this.onTap,
  });

  final int reading;
  final bool selected;
  final bool showCorrectBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.seaMist : AppColors.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.forest : AppColors.line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? AppColors.forest : AppColors.muted,
              size: 19,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$reading PSU',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (showCorrectBadge)
              const Icon(Icons.check_circle_rounded, color: AppColors.forest, size: 18),
          ],
        ),
      ),
    );
  }
}
