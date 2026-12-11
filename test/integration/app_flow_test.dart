import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/main.dart';
import 'package:rooveylearn/pages/simulation/refractometer_calibration_screen.dart';

import '../helpers/fake_services.dart';
import '../helpers/test_app.dart';

const UserProfile _user = UserProfile(
  id: 'user-001',
  name: 'Budi Pesisir',
  email: 'budi@pesisir.org',
  createdAt: '2026-10-18T00:00:00Z',
);

/// End-to-end journeys executed headlessly with `flutter test test/integration`.
///
/// The app is driven through its real widget tree while Supabase-backed
/// services are replaced with in-memory fakes, so the flows are deterministic
/// and require no emulator or network connection.
void main() {
  testWidgets('guest can explore topics and read learning modules',
      (tester) async {
    await pumpRooveyLearnApp(tester);

    expect(find.text('Jelajah tanpa akun'), findsOneWidget);
    await tester.tap(find.text('Jelajah tanpa akun'));
    await settleFrames(tester);
    expect(find.text('Halo, Penjaga Pesisir'), findsOneWidget);

    // Explore a topic and confirm the discovery counter updates.
    await tester.tap(find.byIcon(Icons.explore_outlined));
    await settleFrames(tester);
    expect(find.text('JELAJAH EKOSISTEM'), findsOneWidget);

    final topic = find.text('Daun Mangrove');
    await tester.scrollUntilVisible(
      topic,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(topic);
    await settleFrames(tester);
    expect(find.text('Lanjut menjelajah'), findsOneWidget);
    await tester.tap(find.text('Lanjut menjelajah'));
    await settleFrames(tester);

    expect(find.text('1/5 ditemukan'), findsOneWidget);

    // Guest can read a module freely.
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await settleFrames(tester);
    expect(find.text('JALUR BELAJAR'), findsOneWidget);

    final firstModule = find.text('Kenali Mangrove');
    await tester.scrollUntilVisible(
      firstModule,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(firstModule);
    await settleFrames(tester);
    expect(find.text('Modul belajar'), findsOneWidget);
  });

  testWidgets('authenticated user completes all modules and earns a certificate',
      (tester) async {
    final progress = FakeProgressService(
      quizScore: 85,
      preTestScore: 40,
      welcomeCompleted: true,
    );
    await pumpRooveyLearnApp(
      tester,
      authService: FakeAuthService(initialUser: _user),
      progressService: progress,
    );

    expect(find.text('Halo, Budi'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await settleFrames(tester);

    for (final module in defaultLearningModules) {
      final moduleTitle = find.text(module.title);
      await tester.scrollUntilVisible(
        moduleTitle,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(moduleTitle);
      await settleFrames(tester);

      final completeButton = find.text('Selesaikan Modul');
      await tester.scrollUntilVisible(
        completeButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(completeButton);
      await settleFrames(tester);

      final continueButton = find.text('Lanjutkan belajar');
      await tester.scrollUntilVisible(
        continueButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(continueButton);
      await settleFrames(tester);
    }

    expect(progress.completeModuleCalls, 5);
    expect(progress.issueCertificateCalls, 1);

    await settleFrames(tester, frames: 10);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await settleFrames(tester);

    expect(find.text('100%'), findsOneWidget);

    final certificateTitle = find.text('SERTIFIKAT PENYELESAIAN');
    await tester.scrollUntilVisible(
      certificateTitle,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(certificateTitle, findsOneWidget);
    expect(find.text('Nilai akhir 85%'), findsOneWidget);
  });

  testWidgets('authenticated simulation attempts are recorded end-to-end',
      (tester) async {
    final progress = FakeProgressService(welcomeCompleted: true);
    await pumpRooveyLearnApp(
      tester,
      authService: FakeAuthService(initialUser: _user),
      progressService: progress,
    );

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await settleFrames(tester);

    final activity = find.text('Kalibrasi refraktometer');
    await tester.scrollUntilVisible(
      activity,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(activity);
    await settleFrames(tester);

    expect(find.byType(RefractometerCalibrationScreen), findsOneWidget);

    final reading = find.text('32 PSU');
    await tester.scrollUntilVisible(
      reading,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(reading);
    await tester.pump();
    await tester.tap(find.text('Konfirmasi salinitas'));
    await settleFrames(tester);

    expect(progress.recordedSimulations, hasLength(1));
    expect(
      progress.recordedSimulations.single['simulation_type'],
      'refractometer_calibration',
    );
  });
}
