import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/eyebrow.dart';
import '../../widgets/common/feedback_card.dart';
import '../../widgets/common/selectable_option_tile.dart';
import 'widgets/simulation_scenario_card.dart';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key, required this.onComplete});
  final ValueChanged<bool> onComplete;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const int _correctOptionIndex = 1;
  static const List<String> _options = <String>[
    'Langsung menanam sebanyak mungkin bibit.',
    'Melakukan assessment kondisi dan kesesuaian lokasi.',
    'Menebang seluruh vegetasi agar area terlihat bersih.',
    'Membuat jalur wisata sebelum memeriksa lokasi.',
  ];

  int? _choice;
  bool _rewarded = false;

  @override
  Widget build(BuildContext context) {
    final answered = _choice != null;
    final correct = _choice == _correctOptionIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulasi lapangan', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: <Widget>[
          const Eyebrow(label: 'KAMU ADALAH PENGELOLA MANGROVE'),
          const SizedBox(height: 8),
          Text('Keputusanmu\nberarti.', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 8),
          const Text(
            'Latih pengambilan keputusan sebelum menerapkannya di lapangan.',
            style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 18),
          const SimulationScenarioCard(),
          const SizedBox(height: 18),
          ...List<Widget>.generate(_options.length, (index) {
            final selected = _choice == index;
            final right = answered && index == _correctOptionIndex;
            final wrongSelected = selected && !correct;

            final OptionVisualState optionState;
            if (right) {
              optionState = OptionVisualState.correct;
            } else if (wrongSelected) {
              optionState = OptionVisualState.wrong;
            } else {
              optionState = OptionVisualState.neutral;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SelectableOptionTile(
                index: index,
                text: _options[index],
                state: optionState,
                showCheckWhenCorrect: true,
                selectedBackgroundColor: AppColors.optionCorrectSimBg,
                wrongBackgroundColor: AppColors.errorBg,
                neutralBadgeColor: AppColors.optionBadgeBg,
                padding: 14,
                badgeSize: 31,
                badgeSpacing: 12,
                fontSize: 13,
                lineHeight: 1.4,
                checkIconSize: 18,
                onTap: answered ? null : () => setState(() => _choice = index),
              ),
            );
          }),
          if (answered) ...<Widget>[
            const SizedBox(height: 3),
            FeedbackCard(
              correct: correct,
              message: correct
                  ? 'Tepat. Assessment membantu memahami hidrologi, substrat, pasang surut, dan kondisi vegetasi sebelum memilih tindakan rehabilitasi.'
                  : 'Belum tepat. Penanaman yang berhasil dimulai dengan memahami penyebab kerusakan dan kesesuaian lokasi.',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (!_rewarded) {
                    widget.onComplete(correct);
                    _rewarded = true;
                  }
                  Navigator.of(context).pop();
                },
                child: Text(correct ? 'Simpan hasil' : 'Selesai simulasi'),
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Catatan: simulasi ini untuk pembelajaran dasar. Keputusan lapangan perlu mempertimbangkan panduan teknis dan kondisi lokal.',
              style: TextStyle(color: AppColors.muted, fontSize: 10.5, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
