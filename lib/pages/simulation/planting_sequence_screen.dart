import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/protocol_step.dart';
import '../../repositories/learning_repository.dart';
import '../../widgets/common/feedback_card.dart';
import 'field_activity_scaffold.dart';
import 'sequence_diagnostic_screen.dart';
import 'widgets/planting_sequence_widgets.dart';

class PlantingSequenceScreen extends StatefulWidget {
  const PlantingSequenceScreen({super.key, this.onComplete});

  final ValueChanged<bool>? onComplete;

  @override
  State<PlantingSequenceScreen> createState() => _PlantingSequenceScreenState();
}

class _PlantingSequenceScreenState extends State<PlantingSequenceScreen> {
  static const List<int> _initialShuffleOrder = <int>[2, 0, 3, 1];
  static const String _expectedSequenceKey = '0,1,2,3';

  List<ProtocolStep> _sourceSteps = correctPlantingSteps;
  late List<ProtocolStep> _steps = _buildScrambledSteps(_sourceSteps);
  bool _initializedFromRepo = false;
  bool? _isCorrect;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromRepo) {
      final repoSteps = context.read<LearningRepository?>()?.getPlantingSteps();
      if (repoSteps != null && repoSteps.length >= 4) {
        _sourceSteps = repoSteps;
        _steps = _buildScrambledSteps(_sourceSteps);
      }
      _initializedFromRepo = true;
    }
  }

  List<ProtocolStep> _buildScrambledSteps(List<ProtocolStep> source) {
    return _initialShuffleOrder.map((idx) => source[idx]).toList();
  }

  void _checkSequence() {
    final correct =
        List<int>.generate(_steps.length, (index) => _steps[index].id).join(',') ==
            _expectedSequenceKey;
    setState(() => _isCorrect = correct);
    widget.onComplete?.call(correct);
  }

  void _resetSequence() {
    setState(() {
      _steps = _buildScrambledSteps(_sourceSteps);
      _isCorrect = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FieldActivityScaffold(
      title: 'Urutan penanaman',
      stepLabel: 'Langkah 4 dari 5 · Susun urutan',
      progress: 0.8,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _checkSequence,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Periksa urutan'),
            ),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: _resetSequence,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Ulangi susunan'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
        children: <Widget>[
          const Text(
            'Susun empat langkah penanaman di zona pasang surut.',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 21,
              fontWeight: FontWeight.w600,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Siapkan lokasi dan substrat sebelum memasang propagul.',
            style: TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 14),
          const TidalWindowBanner(),
          const SizedBox(height: 14),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _steps.length,
            onReorderItem: (oldIndex, newIndex) => setState(() {
              final item = _steps.removeAt(oldIndex);
              _steps.insert(newIndex, item);
              _isCorrect = null;
            }),
            itemBuilder: (context, index) {
              final step = _steps[index];
              return PlantingStepReorderTile(
                key: ValueKey<int>(step.id),
                step: step,
                index: index,
                isCorrectOrder: _isCorrect == true,
              );
            },
          ),
          if (_isCorrect != null) ...<Widget>[
            const SizedBox(height: 3),
            FeedbackCard(
              correct: _isCorrect!,
              message: _isCorrect!
                  ? 'Urutan tepat. Periksa lokasi dan siapkan substrat sebelum menanam; catat salinitas dasar setelah propagul terpasang.'
                  : 'Masih ada langkah yang tertukar. Siapkan lokasi dan lubang tanam sebelum memasang propagul, lalu catat salinitas setelah penanaman.',
            ),
            if (_isCorrect!) ...<Widget>[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SequenceDiagnosticScreen()),
                ),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Lanjut ke diagnostik urutan'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
