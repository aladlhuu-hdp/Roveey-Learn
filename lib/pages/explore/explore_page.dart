import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/explorer_topic.dart';
import '../../repositories/learning_repository.dart';
import '../../widgets/common/eyebrow.dart';
import '../../widgets/common/note_card.dart';
import '../../widgets/common/section_heading.dart';
import 'widgets/explore_topic_widgets.dart';
import 'widgets/topic_detail_sheet.dart';

export 'widgets/explore_topic_widgets.dart' show TopicTile;

class ExplorePage extends StatelessWidget {
  const ExplorePage({
    super.key,
    required this.exploredTopics,
    required this.onTopicExplored,
  });

  final Set<String> exploredTopics;
  final ValueChanged<String> onTopicExplored;

  void _showTopic(BuildContext context, ExplorerTopic topic) {
    onTopicExplored(topic.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => TopicDetailSheet(topic: topic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topics = context.read<LearningRepository?>()?.getExplorerTopics() ?? explorerTopics;
    final count = exploredTopics.length;

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
          sliver: SliverList.list(
            children: <Widget>[
              const Eyebrow(label: 'JELAJAH EKOSISTEM'),
              const SizedBox(height: 9),
              Text('Dengar alam\nbercerita.', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 9),
              const Text(
                'Pilih bagian lanskap untuk mengenali fungsi mangrove dan kehidupan yang bergantung padanya.',
                style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              InteractiveSceneCard(
                exploredCount: count,
                totalTopics: topics.length,
                onTopicTap: (topic) => _showTopic(context, topic),
              ),
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'Temukan di ekosistem',
                subtitle: 'Objek yang pernah dibuka tetap bisa dipelajari.',
              ),
              const SizedBox(height: 12),
              ...topics.map((topic) {
                final found = exploredTopics.contains(topic.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TopicTile(
                    topic: topic,
                    explored: found,
                    onTap: () => _showTopic(context, topic),
                  ),
                );
              }),
              const SizedBox(height: 8),
              const NoteCard(
                text:
                    'Setelah menjelajah, lanjutkan dengan simulasi agar kamu dapat mencoba mengambil keputusan untuk rehabilitasi mangrove.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
