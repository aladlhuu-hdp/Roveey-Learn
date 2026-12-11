import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rooveylearn/controllers/app_controller.dart';
import 'package:rooveylearn/pages/quiz/quiz_screen.dart';
import 'package:rooveylearn/repositories/learning_repository.dart';
import 'package:rooveylearn/services/auth_service.dart';
import 'package:rooveylearn/services/progress_service.dart';

import '../helpers/fake_services.dart';

Widget wrapQuiz({
  required LearningRepository repository,
  required AuthService authService,
  required ProgressService progressService,
  required QuizScreen screen,
}) {
  final controller = AppController(
    authService: authService,
    progressService: progressService,
    learningRepository: repository,
  );

  return MultiProvider(
    providers: [
      Provider<LearningRepository>.value(value: repository),
      ChangeNotifierProvider<AppController>.value(value: controller),
    ],
    child: MaterialApp(home: screen),
  );
}

void main() {
  testWidgets('shows a friendly empty state when pre-test bank is missing',
      (tester) async {
    await tester.pumpWidget(
      wrapQuiz(
        repository: FakeLearningRepository(questions: const []),
        authService: FakeAuthService(),
        progressService: FakeProgressService(),
        screen: QuizScreen(isPreTest: true, onComplete: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pre-test Belum Tersedia'), findsOneWidget);
    expect(find.text('Kembali'), findsOneWidget);
  });

  testWidgets('module quiz can be answered and shows a passing result',
      (tester) async {
    await tester.pumpWidget(
      wrapQuiz(
        repository: FakeLearningRepository(),
        authService: FakeAuthService(),
        progressService: FakeProgressService(),
        screen: QuizScreen(
          quizType: 'module',
          moduleId: 1,
          onComplete: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kuis modul 01'), findsOneWidget);
    expect(
      find.text('Ciri utama lingkungan tempat hidup mangrove adalah...'),
      findsOneWidget,
    );

    await tester.tap(
      find.text('Dipengaruhi pasang surut air laut dan bersubstrat lumpur'),
    );
    await tester.pump();

    final submit = find.text('Kirim Jawaban');
    await tester.scrollUntilVisible(
      submit,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('HASIL KUIS MODUL'), findsOneWidget);
    expect(find.text('Kuis Modul Lulus!'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('STATUS: LULUS (>= 80%)'), findsOneWidget);
    expect(find.text('Pembahasan dari Server'), findsOneWidget);
  });

  testWidgets('final assessment walks through questions and evaluates',
      (tester) async {
    await tester.pumpWidget(
      wrapQuiz(
        repository: FakeLearningRepository(),
        authService: FakeAuthService(),
        progressService: FakeProgressService(),
        screen: QuizScreen(
          quizType: 'final',
          onComplete: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asesmen akhir mangrove'), findsOneWidget);
    expect(find.text('1 dari 2'), findsOneWidget);

    await tester.tap(find.text('Hanya memperindah pemandangan'));
    await tester.pump();

    final nextButton = find.text('Pertanyaan Berikutnya');
    await tester.scrollUntilVisible(
      nextButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(nextButton);
    await tester.pump();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('2 dari 2'), findsOneWidget);
    final secondOption = find.text('Kesesuaian lokasi dan kondisi hidrologi');
    await tester.scrollUntilVisible(
      secondOption,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(secondOption);
    await tester.pump();
    await tester.tap(secondOption);
    await tester.pump();

    final submit = find.text('Kirim Jawaban');
    await tester.scrollUntilVisible(
      submit,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(submit);
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('HASIL EVALUASI'), findsOneWidget);
    expect(find.text('Pemahamanmu semakin kuat.'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('STATUS: LULUS (>= 80%)'), findsOneWidget);
  });
}
