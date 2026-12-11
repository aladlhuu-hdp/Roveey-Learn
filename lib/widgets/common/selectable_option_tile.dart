import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum OptionVisualState {
  neutral,
  selected,
  correct,
  wrong,
}

class SelectableOptionTile extends StatelessWidget {
  const SelectableOptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.onTap,
    this.state = OptionVisualState.neutral,
    this.showCheckWhenCorrect = false,
    this.selectedBackgroundColor = AppColors.optionSelectedBg,
    this.wrongBackgroundColor = AppColors.errorBg,
    this.neutralBadgeColor = AppColors.optionBadgeBg,
    this.padding = 14,
    this.badgeSize = 30,
    this.badgeSpacing = 11,
    this.fontSize = 13,
    this.lineHeight = 1.35,
    this.badgeFontSize,
    this.checkIconSize = 18,
  });

  final int index;
  final String text;
  final VoidCallback? onTap;
  final OptionVisualState state;
  final bool showCheckWhenCorrect;
  final Color selectedBackgroundColor;
  final Color wrongBackgroundColor;
  final Color neutralBadgeColor;
  final double padding;
  final double badgeSize;
  final double badgeSpacing;
  final double fontSize;
  final double lineHeight;
  final double? badgeFontSize;
  final double checkIconSize;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = state != OptionVisualState.neutral;
    final isActiveGreen =
        state == OptionVisualState.selected || state == OptionVisualState.correct;
    final showCheckIcon = showCheckWhenCorrect && state == OptionVisualState.correct;

    final Color tileColor;
    final Color borderColor;
    switch (state) {
      case OptionVisualState.selected:
      case OptionVisualState.correct:
        tileColor = selectedBackgroundColor;
        borderColor = AppColors.leaf;
      case OptionVisualState.wrong:
        tileColor = wrongBackgroundColor;
        borderColor = AppColors.errorBorder;
      case OptionVisualState.neutral:
        tileColor = AppColors.paper;
        borderColor = AppColors.line;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: isHighlighted ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: badgeSize,
              height: badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActiveGreen ? AppColors.leaf : neutralBadgeColor,
                shape: BoxShape.circle,
              ),
              child: showCheckIcon
                  ? Icon(Icons.check_rounded, size: checkIconSize, color: Colors.white)
                  : Text(
                      String.fromCharCode(65 + index),
                      style: TextStyle(
                        color: isActiveGreen ? Colors.white : AppColors.forest,
                        fontWeight: FontWeight.w600,
                        fontSize: badgeFontSize,
                      ),
                    ),
            ),
            SizedBox(width: badgeSpacing),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: fontSize,
                  height: lineHeight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
