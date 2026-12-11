import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/models/learning_module.dart';
import 'package:rooveylearn/pages/learn/learn_page.dart';

import '../helpers/test_app.dart';

Widget wrapLearn({
  bool isGuest = false,
  bool Function(int)? isModuleUnlocked,
  VoidCallback? onOpenRefractometer,
  ValueChanged<int>? onOpenModule,
}) {
  return MaterialApp(
    home: Scaffold(
      body: LearnPage(
        completedModules: const <int>{},
        preTestScore: null,
        canTakeFinalQuiz: false,
        isGuest: isGuest,
        isModuleUnlocked: isModuleUnlocked,
        modules: defaultLearningModules,
        onOpenPreTest: () {},
        onOpenModule: onOpenModule ?? (index) {},
        onOpenQuiz: () {},
        onOpenSimulation: () {},
        onOpenSequence: () {},
        onOpenSequenceDiagnostic: () {},
        onOpenRefractometer: onOpenRefractometer ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('renders the learning path header and progress summary',
      (tester) async {
    await tester.pumpWidget(wrapLearn());
    await settleFrames(tester);

    expect(find.text('JALUR BELAJAR'), findsOneWidget);
    expect(find.text('Tumbuh bersama\nmangrove.'), findsOneWidget);
    expect(find.text('0 dari 5 modul selesai'), findsOneWidget);
  });

  testWidgets('guest copy allows reading every module', (tester) async {
    await tester.pumpWidget(wrapLearn(isGuest: true));
    await settleFrames(tester);

    expect(
      find.text('Tamu dapat membaca seluruh modul secara bebas.'),
      findsOneWidget,
    );

    final firstModule = find.text('Kenali Mangrove');
    await tester.scrollUntilVisible(
      firstModule,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(firstModule, findsOneWidget);
    expect(find.text('Terkunci'), findsNothing);
  });

  testWidgets('tapping an unlocked module opens it', (tester) async {
    int? opened;
    await tester.pumpWidget(
      wrapLearn(isModuleUnlocked: (_) => true, onOpenModule: (i) => opened = i),
    );
    await settleFrames(tester);

    final firstModule = find.text('Kenali Mangrove');
    await tester.scrollUntilVisible(
      firstModule,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(firstModule);
    await settleFrames(tester);

    expect(opened, 0);
  });

  testWidgets('locked modules show a lock and cannot be opened',
      (tester) async {
    int? opened;
    await tester.pumpWidget(
      wrapLearn(
        isModuleUnlocked: (index) => index == 0,
        onOpenModule: (i) => opened = i,
      ),
    );
    await settleFrames(tester);

    final lockedModule = find.text('Mengapa Mangrove Penting?');
    await tester.scrollUntilVisible(
      lockedModule,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Terkunci'), findsWidgets);

    await tester.tap(lockedModule);
    await settleFrames(tester);
    expect(opened, isNull);
  });

  testWidgets('exposes the interactive field activities', (tester) async {
    var refractometerOpened = false;
    await tester.pumpWidget(
      wrapLearn(onOpenRefractometer: () => refractometerOpened = true),
    );
    await settleFrames(tester);

    final activity = find.text('Kalibrasi refraktometer');
    await tester.scrollUntilVisible(
      activity,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(activity);
    await settleFrames(tester);

    expect(refractometerOpened, isTrue);
  });
}
