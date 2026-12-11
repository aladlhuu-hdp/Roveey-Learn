import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/common/eyebrow.dart';
import '../../../widgets/mangrove_scene/mangrove_scene.dart';

class AccountFormHeader extends StatelessWidget {
  const AccountFormHeader({
    super.key,
    required this.isRegister,
    required this.onBackOrClose,
  });

  final bool isRegister;
  final VoidCallback onBackOrClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.forest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.spa_rounded, color: AppColors.accentMint, size: 24),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'ROOVEYLEARN',
                    style: TextStyle(
                      color: AppColors.forestDeep,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'BELAJAR UNTUK PESISIR',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isRegister ? 'Kembali ke masuk' : 'Lanjut tanpa akun',
              onPressed: onBackOrClose,
              icon: Icon(
                isRegister ? Icons.arrow_back_rounded : Icons.close_rounded,
                color: AppColors.forest,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: const MangroveScene(height: 142, showHotspots: false, compact: true),
        ),
        const SizedBox(height: 25),
        Eyebrow(label: isRegister ? 'MULAI PERJALANANMU' : 'AKUN ROOVEYLEARN'),
        const SizedBox(height: 8),
        Text(
          isRegister ? 'Buat akun baru.' : 'Selamat datang\nkembali.',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 7),
        Text(
          isRegister
              ? 'Siapkan ruang untuk menyimpan perjalanan belajarmu.'
              : 'Masuk untuk melanjutkan perjalanan menjaga pesisir.',
          style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
        ),
      ],
    );
  }
}
