import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/common/eyebrow.dart';
import '../../../widgets/mangrove_scene/mangrove_scene.dart';

class SimulationScenarioCard extends StatelessWidget {
  const SimulationScenarioCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          MangroveScene(height: 180, showHotspots: false, compact: false),
          Padding(
            padding: EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Eyebrow(label: 'SKENARIO 01'),
                SizedBox(height: 7),
                Text(
                  'Sebuah kawasan pesisir akan direhabilitasi. Kamu diminta mengoordinasikan langkah pertama tim.',
                  style: TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Apa yang sebaiknya dilakukan terlebih dahulu?',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
