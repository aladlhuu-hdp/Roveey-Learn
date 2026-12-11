import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class AccountFormFooter extends StatelessWidget {
  const AccountFormFooter({
    super.key,
    required this.isRegister,
    required this.errorMessage,
    required this.onSwitchMode,
    required this.onContinueWithoutAccount,
  });

  final bool isRegister;
  final String? errorMessage;
  final VoidCallback onSwitchMode;
  final VoidCallback onContinueWithoutAccount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              isRegister ? 'Sudah punya akun?' : 'Belum punya akun?',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            TextButton(
              onPressed: onSwitchMode,
              child: Text(isRegister ? 'Masuk' : 'Daftar'),
            ),
          ],
        ),
        if (errorMessage != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            style: const TextStyle(color: AppColors.errorDark, fontSize: 12),
          ),
        ],
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.surfaceInfoGreen,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.info_outline_rounded, color: AppColors.forest, size: 18),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Akun tersimpan hanya di perangkat ini. Kata sandi tidak disimpan, dan akun tidak tersinkron ke server.',
                  style: TextStyle(color: AppColors.forestDeep, fontSize: 11, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            onPressed: onContinueWithoutAccount,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: const Text('Lanjutkan tanpa akun'),
          ),
        ),
      ],
    );
  }
}
