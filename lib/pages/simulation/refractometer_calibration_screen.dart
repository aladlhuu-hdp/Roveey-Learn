import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/feedback_card.dart';
import '../../widgets/common/note_card.dart';
import 'field_activity_scaffold.dart';
import 'widgets/calibration_slider_card.dart';
import 'widgets/refractometer_dial.dart';
import 'widgets/salinity_reading_option_tile.dart';

class RefractometerCalibrationScreen extends StatefulWidget {
  const RefractometerCalibrationScreen({super.key, this.onComplete});

  final ValueChanged<bool>? onComplete;

  @override
  State<RefractometerCalibrationScreen> createState() => _RefractometerCalibrationScreenState();
}

class _RefractometerCalibrationScreenState extends State<RefractometerCalibrationScreen> {
  static const int _baseSalinityPsu = 35;
  static const int _targetSalinityPsu = 32;
  static const double _minOffsetPsu = -5;
  static const double _maxOffsetPsu = 5;
  static const int _offsetDivisions = 10;
  static const double _activityProgress = 0.72;
  static const List<int> _readings = <int>[24, 32, 38, 45];

  double _offset = 0;
  int? _selectedReading;
  bool _confirmed = false;

  void _resetCalibration() {
    setState(() {
      _offset = 0;
      _selectedReading = null;
      _confirmed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final correctedReading = _baseSalinityPsu + _offset.round();
    final isCorrect =
        correctedReading == _targetSalinityPsu && _selectedReading == _targetSalinityPsu;

    return FieldActivityScaffold(
      title: 'Kalibrasi refraktometer',
      stepLabel: 'Unit 3 · Ukur air pori',
      progress: _activityProgress,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _selectedReading == null
                  ? null
                  : () {
                      setState(() => _confirmed = true);
                      widget.onComplete?.call(isCorrect);
                    },
              icon: const Icon(Icons.verified_outlined),
              label: const Text('Konfirmasi salinitas'),
            ),
          ),
          TextButton(
            onPressed: _resetCalibration,
            child: const Text('Atur ulang kalibrasi'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
        children: <Widget>[
          const Text(
            'Kalibrasi dan baca refraktometer',
            style: TextStyle(
              fontSize: 21,
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Atur koreksi kalibrasi, lalu pilih pembacaan salinitas air pori yang sesuai.',
            style: TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 17),
          RefractometerDial(correctedReading: correctedReading),
          const SizedBox(height: 18),
          CalibrationSliderCard(
            offset: _offset,
            targetSalinityPsu: _targetSalinityPsu,
            minOffset: _minOffsetPsu,
            maxOffset: _maxOffsetPsu,
            divisions: _offsetDivisions,
            onChanged: (value) => setState(() {
              _offset = value;
              _confirmed = false;
            }),
          ),
          const SizedBox(height: 17),
          const Text(
            'Pilih hasil pembacaan',
            style: TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ..._readings.map((reading) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SalinityReadingOptionTile(
                reading: reading,
                selected: _selectedReading == reading,
                showCorrectBadge: _confirmed && reading == _targetSalinityPsu,
                onTap: () => setState(() {
                  _selectedReading = reading;
                  _confirmed = false;
                }),
              ),
            );
          }),
          if (_confirmed) ...<Widget>[
            const SizedBox(height: 3),
            FeedbackCard(
              correct: isCorrect,
              message: isCorrect
                  ? 'Reading cocok dengan offset kalibrasi. Nilai $_targetSalinityPsu PSU berada pada rentang yang dipakai dalam skenario pembelajaran ini untuk contoh lokasi Rhizophora.'
                  : 'Pembacaan belum cocok. Sesuaikan offset sampai tampilan terkoreksi menjadi $_targetSalinityPsu PSU, lalu pilih $_targetSalinityPsu PSU sebagai hasil pengamatan.',
            ),
          ],
          const SizedBox(height: 8),
          const NoteCard(
            text:
                'Simulasi edukatif: angka awal 35 PSU dan target 32 PSU merupakan skenario latihan, bukan hasil pengukuran lapangan.',
          ),
        ],
      ),
    );
  }
}
