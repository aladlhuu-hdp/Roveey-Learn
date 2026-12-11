import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class DiagnosticStepTile extends StatelessWidget {
  const DiagnosticStepTile({
    super.key,
    required this.index,
    required this.stepText,
    required this.selected,
    required this.misplaced,
    required this.checked,
    required this.misplacedHint,
    required this.onTap,
  });

  final int index;
  final String stepText;
  final bool selected;
  final bool misplaced;
  final bool checked;
  final String? misplacedHint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final correctMark = checked && !misplaced;
    final wrongMark = checked && misplaced;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: wrongMark
              ? AppColors.errorBgSoft
              : (correctMark || selected)
                  ? AppColors.seaMist
                  : AppColors.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: wrongMark
                ? AppColors.errorBorderAlt
                : (correctMark || selected)
                    ? AppColors.forest
                    : AppColors.line,
            width: selected || checked ? 1.3 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 27,
              height: 27,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: wrongMark
                    ? AppColors.error
                    : correctMark
                        ? AppColors.forest
                        : AppColors.seaMist,
                shape: BoxShape.circle,
              ),
              child: checked
                  ? Icon(
                      wrongMark ? Icons.priority_high_rounded : Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    )
                  : Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.forest,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    stepText,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  if (checked && misplaced && misplacedHint != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      misplacedHint!,
                      style: const TextStyle(
                        color: AppColors.errorDark,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!checked)
              Icon(
                selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                color: selected ? AppColors.forest : AppColors.muted,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
