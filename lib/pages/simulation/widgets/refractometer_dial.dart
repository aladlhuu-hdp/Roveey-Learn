import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class RefractometerDial extends StatelessWidget {
  const RefractometerDial({
    super.key,
    required this.correctedReading,
  });

  final int correctedReading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 204,
        height: 204,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.forestDeep,
          border: Border.all(color: AppColors.refractometerBorder, width: 5),
        ),
        child: Container(
          margin: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                AppColors.forest,
                AppColors.forestDeep,
                AppColors.refractometerLensLight,
                AppColors.paper,
              ],
              stops: <double>[0, .45, .46, 1],
            ),
            border: Border.all(color: AppColors.refractometerInnerBorder, width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentMint,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'AIR PORI',
                  style: TextStyle(
                    color: AppColors.forestDeep,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$correctedReading',
                style: const TextStyle(
                  color: AppColors.forestDeep,
                  fontSize: 35,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
              const Text(
                'PSU',
                style: TextStyle(
                  color: AppColors.forestDeep,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'HASIL TERKOREKSI',
                style: TextStyle(
                  color: AppColors.forestDeep,
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
