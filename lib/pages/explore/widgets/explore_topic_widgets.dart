import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/explorer_topic.dart';
import '../../../widgets/mangrove_scene/mangrove_scene.dart';

class InteractiveSceneCard extends StatelessWidget {
  const InteractiveSceneCard({
    super.key,
    required this.exploredCount,
    required this.totalTopics,
    required this.onTopicTap,
  });

  final int exploredCount;
  final int totalTopics;
  final ValueChanged<ExplorerTopic> onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          MangroveScene(
            height: 315,
            showHotspots: true,
            compact: false,
            onTopicTap: onTopicTap,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 0, 9, 8),
            child: Row(
              children: <Widget>[
                const Icon(Icons.touch_app_rounded, size: 19, color: AppColors.forest),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Ketuk titik yang berdenyut',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '$exploredCount/$totalTopics ditemukan',
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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

class TopicTile extends StatelessWidget {
  const TopicTile({
    super.key,
    required this.topic,
    required this.explored,
    required this.onTap,
  });

  final ExplorerTopic topic;
  final bool explored;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(topic.icon, color: AppColors.forest, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      topic.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      topic.tagline,
                      style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(
                explored ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                size: explored ? 20 : 15,
                color: explored ? AppColors.leaf : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
