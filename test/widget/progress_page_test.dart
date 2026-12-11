import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/models/user_profile.dart';
import 'package:rooveylearn/pages/progress/progress_page.dart';

import '../helpers/test_app.dart';

const UserProfile _user = UserProfile(
  id: 'user-001',
  name: 'Budi Pesisir',
  email: 'budi@pesisir.org',
  createdAt: '2026-10-18T00:00:00Z',
);

Widget wrapProgress({
  UserProfile? profile,
  Set<int> completedModules = const <int>{},
  int exploredCount = 0,
  int? quizScore,
  int? preTestScore,
  String? certificateId,
  String? certificateIssuedAt,
  VoidCallback? onClaimCertificate,
}) {
  return MaterialApp(
    home: ProgressPage(
      completedModules: completedModules,
      totalModules: 5,
      exploredCount: exploredCount,
      quizScore: quizScore,
      preTestScore: preTestScore,
      profile: profile,
      certificateId: certificateId,
      certificateIssuedAt: certificateIssuedAt,
      onClaimCertificate: onClaimCertificate,
    ),
  );
}

void main() {
  testWidgets('guests are prompted to sign in', (tester) async {
    await tester.pumpWidget(wrapProgress());
    await settleFrames(tester);

    expect(find.text('PERJALANAN BELAJARMU'), findsOneWidget);
    expect(find.text('Masuk untuk Menyimpan Progres'), findsOneWidget);
  });

  testWidgets('authenticated progress shows partial completion',
      (tester) async {
    await tester.pumpWidget(
      wrapProgress(
        profile: _user,
        completedModules: <int>{1, 2},
        exploredCount: 2,
        quizScore: 60,
        preTestScore: 40,
      ),
    );
    await settleFrames(tester);

    expect(find.text('40%'), findsOneWidget);
    expect(find.text('2 dari 5 modul'), findsOneWidget);
    expect(find.text('Dalam perjalanan'), findsOneWidget);
    expect(
      find.text('2 dari 5 objek ekosistem ditemukan'),
      findsOneWidget,
    );
    expect(
      find.text('Pre-test 40%  ·  Post-test 60%'),
      findsOneWidget,
    );
    expect(find.text('+20 poin'), findsOneWidget);
  });

  testWidgets('shows the issued certificate once unlocked', (tester) async {
    await tester.pumpWidget(
      wrapProgress(
        profile: _user,
        completedModules: <int>{1, 2, 3, 4, 5},
        exploredCount: 5,
        quizScore: 85,
        preTestScore: 40,
        certificateId: 'ROOVEY-20261018-ABC123',
        certificateIssuedAt: '2026-10-18T10:00:00Z',
      ),
    );
    await settleFrames(tester);

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Semua materi selesai'), findsOneWidget);

    final certificateTitle = find.text('SERTIFIKAT PENYELESAIAN');
    await tester.scrollUntilVisible(
      certificateTitle,
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(certificateTitle, findsOneWidget);
    expect(find.text('Nilai akhir 85%'), findsOneWidget);
    expect(find.text('ID ROOVEY-20261018-ABC123'), findsOneWidget);
    expect(find.text('Terbitkan Sertifikat Sekarang'), findsNothing);
  });

  testWidgets('offers a claim button when eligible but not issued',
      (tester) async {
    var claimed = false;
    await tester.pumpWidget(
      wrapProgress(
        profile: _user,
        completedModules: <int>{1, 2, 3, 4, 5},
        quizScore: 90,
        onClaimCertificate: () => claimed = true,
      ),
    );
    await settleFrames(tester);

    final claimButton = find.text('Terbitkan Sertifikat Sekarang');
    await tester.scrollUntilVisible(
      claimButton,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(claimButton, findsOneWidget);

    await tester.ensureVisible(claimButton);
    await tester.pump();
    await tester.tap(claimButton);
    await settleFrames(tester);
    expect(claimed, isTrue);
  });
}
