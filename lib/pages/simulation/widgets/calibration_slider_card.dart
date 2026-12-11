import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CalibrationSliderCard extends StatelessWidget {
  const CalibrationSliderCard({
    super.key,
    required this.offset,
    required this.targetSalinityPsu,
    required this.minOffset,
    required this.maxOffset,
    required this.divisions,
    required this.onChanged,
  });

  final double offset;
  final int targetSalinityPsu;
  final double minOffset;
  final double maxOffset;
  final int divisions;
  final ValueChanged<double> onChanged;

  String get _formattedOffset => '${offset >= 0 ? '+' : ''}${offset.toStringAsFixed(0)} PSU';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Koreksi kalibrasi',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _formattedOffset,
                style: const TextStyle(
                  color: AppColors.forest,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sesuaikan hingga sampel menunjukkan $targetSalinityPsu PSU.',
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          Slider(
            value: offset,
            min: minOffset,
            max: maxOffset,
            divisions: divisions,
            label: _formattedOffset,
            onChanged: onChanged,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '−${minOffset.abs().toStringAsFixed(0)} PSU',
                style: const TextStyle(color: AppColors.muted, fontSize: 9),
              ),
              const Text('0', style: TextStyle(color: AppColors.muted, fontSize: 9)),
              Text(
                '+${maxOffset.toStringAsFixed(0)} PSU',
                style: const TextStyle(color: AppColors.muted, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
