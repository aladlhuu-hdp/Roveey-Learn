import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/pages/simulation/planting_sequence_screen.dart';
import 'package:rooveylearn/pages/simulation/refractometer_calibration_screen.dart';
import 'package:rooveylearn/pages/simulation/sequence_diagnostic_screen.dart';

import '../helpers/test_app.dart';

Widget wrap(Widget screen) => MaterialApp(home: screen);

void main() {
  group('Refractometer calibration', () {
    testWidgets('confirms the selected reading and reports the outcome',
        (tester) async {
      bool? outcome;
      await tester.pumpWidget(
        wrap(RefractometerCalibrationScreen(onComplete: (ok) => outcome = ok)),
      );
      await settleFrames(tester);

      expect(find.text('Kalibrasi refraktometer'), findsOneWidget);
      expect(find.text('AIR PORI'), findsOneWidget);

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

      expect(outcome, isFalse);
      final feedback = find.textContaining('Pembacaan belum cocok');
      await tester.scrollUntilVisible(
        feedback,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(feedback, findsOneWidget);
    });
  });

  group('Planting sequence', () {
    testWidgets('flags the default shuffled order as incorrect',
        (tester) async {
      bool? outcome;
      await tester.pumpWidget(
        wrap(PlantingSequenceScreen(onComplete: (ok) => outcome = ok)),
      );
      await settleFrames(tester);

      expect(find.text('Urutan penanaman'), findsOneWidget);

      await tester.tap(find.text('Periksa urutan'));
      await settleFrames(tester);

      expect(outcome, isFalse);
      final feedback = find.textContaining('Masih ada langkah yang tertukar');
      await tester.scrollUntilVisible(
        feedback,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(feedback, findsOneWidget);
    });

    testWidgets('reset clears previous feedback', (tester) async {
      await tester.pumpWidget(wrap(const PlantingSequenceScreen()));
      await settleFrames(tester);

      await tester.tap(find.text('Periksa urutan'));
      await settleFrames(tester);
      final feedback = find.textContaining('Masih ada langkah yang tertukar');
      await tester.scrollUntilVisible(
        feedback,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(feedback, findsWidgets);

      final resetButton = find.text('Ulangi susunan');
      await tester.scrollUntilVisible(
        resetButton,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(resetButton);
      await settleFrames(tester);
      expect(feedback, findsNothing);
    });
  });

  group('Sequence diagnostic', () {
    testWidgets('rewards selecting the two misplaced steps', (tester) async {
      bool? outcome;
      await tester.pumpWidget(
        wrap(SequenceDiagnosticScreen(onComplete: (ok) => outcome = ok)),
      );
      await settleFrames(tester);

      final misplacedSalinity =
          find.text('Catat salinitas awal air pori pascatanam');
      await tester.scrollUntilVisible(
        misplacedSalinity,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(misplacedSalinity);
      await tester.pump();

      final misplacedHole =
          find.text('Gali lubang tanam dan siapkan pengikat propagul');
      await tester.scrollUntilVisible(
        misplacedHole,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(misplacedHole);
      await tester.pump();

      await tester.tap(find.text('Periksa jawaban'));
      await settleFrames(tester);

      expect(outcome, isTrue);
      final feedback = find.textContaining('Tepat.');
      await tester.scrollUntilVisible(
        feedback,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(feedback, findsOneWidget);
    });

    testWidgets('flags an incomplete selection as incorrect', (tester) async {
      bool? outcome;
      await tester.pumpWidget(
        wrap(SequenceDiagnosticScreen(onComplete: (ok) => outcome = ok)),
      );
      await settleFrames(tester);

      await tester.tap(find.text('Periksa jawaban'));
      await settleFrames(tester);

      expect(outcome, isFalse);
    });
  });
}
