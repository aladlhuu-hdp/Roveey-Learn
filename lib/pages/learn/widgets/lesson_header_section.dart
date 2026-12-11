import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/learning_module.dart';
import '../../../widgets/common/eyebrow.dart';
import '../../../widgets/mangrove_scene/mangrove_scene.dart';

class LessonHeaderSection extends StatelessWidget {
  const LessonHeaderSection({
    super.key,
    required this.module,
  });

  final LearningModule module;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Eyebrow(label: 'PELAJARI · AMATI · TERAPKAN'),
        const SizedBox(height: 8),
        Text(module.title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 5),
        Text(
          module.subtitle,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: const MangroveScene(height: 195, showHotspots: false, compact: false),
        ),
      ],
    );
  }
}
