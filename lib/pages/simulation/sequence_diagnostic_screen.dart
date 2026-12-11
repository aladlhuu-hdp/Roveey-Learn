import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/feedback_card.dart';
import 'field_activity_scaffold.dart';
import 'widgets/diagnostic_step_tile.dart';

class SequenceDiagnosticScreen extends StatefulWidget {
  const SequenceDiagnosticScreen({super.key, this.onComplete});

  final ValueChanged<bool>? onComplete;

  @override
  State<SequenceDiagnosticScreen> createState() => _SequenceDiagnosticScreenState();
}

class _SequenceDiagnosticScreenState extends State<SequenceDiagnosticScreen> {
  static const List<String> _diagnosticSteps = <String>[
    'Analisis elevasi substrat dan rentang pasang',
    'Catat salinitas awal air pori pascatanam',
    'Pasang ajir bambu untuk meredam arus gelombang',
    'Gali lubang tanam dan siapkan pengikat propagul',
  ];
  static const Set<int> _misplacedPositions = <int>{1, 3};

  final Set<int> _selectedPositions = <int>{};
  bool _checked = false;

  bool get _isSelectionCorrect =>
      _selectedPositions.length == _misplacedPositions.length &&
      _selectedPositions.containsAll(_misplacedPositions);

  void _check() {
    setState(() => _checked = true);
    widget.onComplete?.call(_isSelectionCorrect);
  }

  String? _misplacedHintForIndex(int index) {
    if (!_misplacedPositions.contains(index)) return null;
    return index == 1
        ? 'Pindahkan ke setelah penanaman: salinitas dasar dicatat setelah propagul terpasang.'
        : 'Pindahkan sebelum memasang ajir: lubang tanam perlu disiapkan lebih dahulu.';
  }

  @override
  Widget build(BuildContext context) {
    final correct = _isSelectionCorrect;

    return FieldActivityScaffold(
      title: 'Diagnostik urutan',
      stepLabel: 'Langkah 5 dari 5 · Protokol lapangan',
      progress: 1,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _check,
              icon: const Icon(Icons.rule_rounded),
              label: const Text('Periksa jawaban'),
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              _selectedPositions.clear();
              _checked = false;
            }),
            child: const Text('Hapus pilihan'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
        children: <Widget>[
          const Text(
            'Urutan kerja memengaruhi kestabilan tanam.',
            style: TextStyle(
              fontSize: 21,
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Dua langkah berada di posisi yang keliru. Pilih semua langkah yang perlu dipindahkan, lalu periksa jawabanmu.',
            style: TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 16),
          ...List<Widget>.generate(_diagnosticSteps.length, (index) {
            final selected = _selectedPositions.contains(index);
            final misplaced = _misplacedPositions.contains(index);
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: DiagnosticStepTile(
                index: index,
                stepText: _diagnosticSteps[index],
                selected: selected,
                misplaced: misplaced,
                checked: _checked,
                misplacedHint: _misplacedHintForIndex(index),
                onTap: _checked
                    ? null
                    : () => setState(() {
                          if (selected) {
                            _selectedPositions.remove(index);
                          } else {
                            _selectedPositions.add(index);
                          }
                        }),
              ),
            );
          }),
          if (_checked) ...<Widget>[
            const SizedBox(height: 3),
            FeedbackCard(
              correct: correct,
              message: correct
                  ? 'Tepat. Salinitas dasar dicatat setelah penanaman, sedangkan lubang tanam perlu disiapkan sebelum memasang ajir.'
                  : 'Belum tepat. Pilih pencatatan salinitas pascatanam dan persiapan lubang tanam sebelum pemasangan ajir.',
            ),
          ],
        ],
      ),
    );
  }
}
