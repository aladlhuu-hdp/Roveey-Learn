import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/learning_module.dart';
import '../../../widgets/common/eyebrow.dart';

class TakeawayCalloutCard extends StatelessWidget {
  const TakeawayCalloutCard({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.takeawayCardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.spa_rounded, size: 23, color: AppColors.forest),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Ingat poin ini',
                  style: TextStyle(
                    color: AppColors.forest,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.forestDeep,
                    fontSize: 12,
                    height: 1.5,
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

class LessonMaterialsSection extends StatelessWidget {
  const LessonMaterialsSection({
    super.key,
    required this.materials,
    required this.fallbackContent,
    required this.fallbackTakeaway,
  });

  final List<LearningMaterial> materials;
  final String fallbackContent;
  final String fallbackTakeaway;

  @override
  Widget build(BuildContext context) {
    if (materials.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Eyebrow(label: '01 · PAHAMI'),
          const SizedBox(height: 7),
          Text(
            fallbackContent,
            style: const TextStyle(color: AppColors.ink, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 16),
          TakeawayCalloutCard(text: fallbackTakeaway),
          const SizedBox(height: 24),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List<Widget>.generate(materials.length, (matIndex) {
        final mat = materials[matIndex];
        final stepNum = (matIndex + 1).toString().padLeft(2, '0');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Eyebrow(label: '$stepNum · ${mat.title.toUpperCase()}'),
            const SizedBox(height: 7),
            Text(
              mat.content,
              style: const TextStyle(color: AppColors.ink, fontSize: 14, height: 1.6),
            ),
            if (mat.takeaway != null && mat.takeaway!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              TakeawayCalloutCard(text: mat.takeaway!),
            ],
            const SizedBox(height: 24),
          ],
        );
      }),
    );
  }
}
