import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/protocol_step.dart';

class TidalWindowBanner extends StatelessWidget {
  const TidalWindowBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.seaMist,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: <Widget>[
          Icon(Icons.water_drop_outlined, color: AppColors.forest, size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'JENDELA IDEAL  ·  Surut terendah (0–0,4 m)',
              style: TextStyle(
                color: AppColors.forestDeep,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlantingStepReorderTile extends StatelessWidget {
  const PlantingStepReorderTile({
    super.key,
    required this.step,
    required this.index,
    required this.isCorrectOrder,
  });

  final ProtocolStep step;
  final int index;
  final bool isCorrectOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCorrectOrder ? AppColors.seaMist : AppColors.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isCorrectOrder ? AppColors.forest : AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 27,
            height: 27,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCorrectOrder ? AppColors.forest : AppColors.seaMist,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: isCorrectOrder ? Colors.white : AppColors.forest,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.only(left: 7, top: 4),
              child: Icon(Icons.drag_indicator_rounded, color: AppColors.muted, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
