import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/main.dart';

import '../helpers/fake_services.dart';

const UserProfile testUser = UserProfile(
  id: 'user-001',
  name: 'Budi Pesisir',
  email: 'budi@pesisir.org',
  createdAt: '2026-10-18T00:00:00Z',
);

QuizSubmitResult buildResult({
  required String quizType,
  int? moduleId,
  required int score,
  int answers = 5,
  int attempt = 1,
}) {
  return QuizSubmitResult(
    assessmentId: 'assessment-$attempt',
    quizType: quizType,
    moduleId: moduleId,
    score: score,
    totalQuestions: answers,
    correctAnswers: (score / 100 * answers).round(),
    isPassed: score >= 80,
    attemptNumber: attempt,
    evaluations: const <QuizEvaluation>[],
  );
}

AppController buildController({
  FakeAuthService? authService,
  FakeProgressService? progressService,
  FakeLearningRepository? learningRepository,
}) {
  return AppController(
    authService: authService ?? FakeAuthService(),
    progressService: progressService ?? FakeProgressService(),
    learningRepository: learningRepository ?? FakeLearningRepository(),
  );
}

void main() {
  group('AppController.init', () {
    test('loads default modules for a guest with empty progress', () async {
      final controller = buildController();
      await controller.init();

      expect(controller.isLoading, isFalse);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.modules, hasLength(5));
      expect(controller.completedModules, isEmpty);
      expect(controller.exploredTopics, isEmpty);
      expect(controller.hasCompletedWelcome, isFalse);
      expect(controller.quizScore, isNull);
      expect(controller.errorMessage, isNull);
    });

    test('hydrates server progress for an authenticated user', () async {
      const certificate = CertificateData(
        certificateId: 'c-1',
        certificateNumber: 'ROOVEY-20261018-ABC123',
        participantName: 'Budi Pesisir',
        finalScore: 90,
        issuedAt: '2026-10-18T00:00:00Z',
      );
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(
          completedModules: <int>{1, 2},
          quizScore: 90,
          preTestScore: 50,
          certificate: certificate,
          welcomeCompleted: true,
          exploredTopics: <String>{'leaves'},
        ),
      );
      await controller.init();

      expect(controller.isAuthenticated, isTrue);
      expect(controller.hasCompletedWelcome, isTrue);
      expect(controller.completedModules, containsAll(<int>[1, 2]));
      expect(controller.quizScore, 90);
      expect(controller.preTestScore, 50);
      expect(controller.certificate, isNotNull);
      expect(controller.exploredTopics, contains('leaves'));
    });

    test('falls back to default modules when the repository fails', () async {
      final controller = buildController(
        learningRepository: FakeLearningRepository(
          getModulesError: Exception('offline'),
        ),
      );
      await controller.init();

      expect(controller.isLoading, isFalse);
      expect(controller.modules, hasLength(5));
      expect(controller.errorMessage, isNull);
    });

    test('records a friendly error when server progress cannot load', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(
          loadProgressError: Exception('server down'),
        ),
      );
      await controller.init();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, 'Gagal memuat aplikasi. Coba lagi.');
      expect(controller.errorMessage, isNot(contains('server down')));
    });
  });

  group('Module unlock rules', () {
    test('guest can read every module', () async {
      final controller = buildController();
      await controller.init();

      for (var i = 0; i < controller.modules.length; i++) {
        expect(controller.isModuleUnlocked(i), isTrue, reason: 'index $i');
      }
    });

    test('authenticated user follows sequential unlocking', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
      );
      await controller.init();

      expect(controller.isModuleUnlocked(0), isTrue);
      expect(controller.isModuleUnlocked(1), isFalse);
      expect(controller.isModuleUnlocked(-1), isFalse);
      expect(controller.isModuleUnlocked(99), isFalse);

      await controller.completeModule(1);
      expect(controller.isModuleUnlocked(1), isTrue);
      expect(controller.isModuleUnlocked(2), isFalse);
    });

    test('a completed target module stays unlocked', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(completedModules: <int>{2}),
      );
      await controller.init();

      expect(controller.isModuleUnlocked(1), isTrue);
      expect(controller.isModuleUnlocked(2), isTrue);
    });
  });

  group('AppController.completeModule', () {
    test('is a no-op for guests', () async {
      final progress = FakeProgressService();
      final controller = buildController(progressService: progress);
      await controller.init();

      await controller.completeModule(1);

      expect(controller.completedModules, isEmpty);
      expect(progress.completeModuleCalls, 0);
    });

    test('adds the module for authenticated users', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
      );
      await controller.init();

      await controller.completeModule(1);

      expect(controller.completedModules, contains(1));
    });

    test('propagates the sequential prerequisite error', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
      );
      await controller.init();
      await controller.completeModule(1);

      await expectLater(
        controller.completeModule(3),
        throwsA(isA<Exception>()),
      );
    });

    test('auto-issues a certificate after the final module when passed', () async {
      final progress = FakeProgressService(
        completedModules: <int>{1, 2, 3, 4},
        quizScore: 85,
      );
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: progress,
      );
      await controller.init();

      await controller.completeModule(5);

      expect(controller.completedModules, hasLength(5));
      expect(progress.issueCertificateCalls, 1);
      expect(controller.certificate, isNotNull);
    });

    test('does not auto-issue a certificate before reaching 80%', () async {
      final progress = FakeProgressService(
        completedModules: <int>{1, 2, 3, 4},
        quizScore: 60,
      );
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: progress,
      );
      await controller.init();

      await controller.completeModule(5);

      expect(progress.issueCertificateCalls, 0);
      expect(controller.certificate, isNull);
    });
  });

  group('AppController.submitQuiz', () {
    test('stores the pre-test score separately', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
      );
      await controller.init();

      final result = await controller.submitQuiz(
        quizType: 'pretest',
        answers: <Map<String, dynamic>>[
          <String, dynamic>{'question_id': 'q1', 'selected_option': 0},
          <String, dynamic>{'question_id': 'q2', 'selected_option': 1},
          <String, dynamic>{'question_id': 'q3', 'selected_option': 2},
        ],
      );

      expect(result.score, 100);
      expect(controller.preTestScore, 100);
      expect(controller.quizScore, isNull);
    });

    test('keeps the best final score across attempts', () async {
      var attempt = 0;
      final progress = FakeProgressService(
        submitQuizOverride: (type, moduleId, answers) {
          attempt++;
          final score = attempt == 1 ? 90 : 80;
          return buildResult(
            quizType: type,
            moduleId: moduleId,
            score: score,
            answers: answers.length,
            attempt: attempt,
          );
        },
      );
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: progress,
      );
      await controller.init();

      final answers = <Map<String, dynamic>>[
        <String, dynamic>{'question_id': 'q1', 'selected_option': 0},
      ];
      await controller.submitQuiz(quizType: 'final', answers: answers);
      await controller.submitQuiz(quizType: 'final', answers: answers);

      expect(controller.quizScore, 90);
      expect(progress.submitQuizCalls, 2);
    });

    test('issues a certificate when a passing final completes all modules',
        () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(
          completedModules: <int>{1, 2, 3, 4, 5},
        ),
      );
      await controller.init();

      await controller.submitQuiz(
        quizType: 'final',
        answers: <Map<String, dynamic>>[
          <String, dynamic>{'question_id': 'q1', 'selected_option': 0},
        ],
      );

      expect(controller.quizScore, 100);
      expect(controller.certificate, isNotNull);
    });
  });

  group('AppController.tryIssueCertificate', () {
    test('returns null for guests', () async {
      final controller = buildController();
      await controller.init();
      expect(await controller.tryIssueCertificate(), isNull);
    });

    test('returns and stores the certificate for authenticated users',
        () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(quizScore: 88),
      );
      await controller.init();

      final certificate = await controller.tryIssueCertificate();

      expect(certificate, isNotNull);
      expect(controller.certificate, isNotNull);
      expect(controller.certificateId, contains('ROOVEY-'));
    });

    test('swallows server errors and keeps the certificate empty', () async {
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: FakeProgressService(
          issueCertificateError: Exception('rpc failed'),
        ),
      );
      await controller.init();

      expect(await controller.tryIssueCertificate(), isNull);
      expect(controller.certificate, isNull);
    });
  });

  group('AppController.recordSimulation', () {
    test('ignores guest attempts', () async {
      final progress = FakeProgressService();
      final controller = buildController(progressService: progress);
      await controller.init();

      await controller.recordSimulation(
        simulationType: 'decision_making',
        isSuccess: true,
      );

      expect(progress.recordedSimulations, isEmpty);
    });

    test('records authenticated attempts with metadata', () async {
      final progress = FakeProgressService();
      final controller = buildController(
        authService: FakeAuthService(initialUser: testUser),
        progressService: progress,
      );
      await controller.init();

      await controller.recordSimulation(
        simulationType: 'planting_sequence',
        moduleId: 3,
        isSuccess: false,
        score: 40,
        feedback: 'Urutan salah',
      );

      expect(progress.recordedSimulations, hasLength(1));
      final record = progress.recordedSimulations.single;
      expect(record['simulation_type'], 'planting_sequence');
      expect(record['module_id'], 3);
      expect(record['is_success'], isFalse);
      expect(record['score'], 40);
      expect(record['feedback'], 'Urutan salah');
    });
  });

  group('AppController exploration & navigation', () {
    test('exploreTopic de-duplicates and persists via ProgressService',
        () async {
      final progress = FakeProgressService();
      final controller = buildController(progressService: progress);
      await controller.init();

      controller.exploreTopic('leaves');
      controller.exploreTopic('leaves');
      controller.exploreTopic('roots');

      expect(controller.exploredTopics, hasLength(2));
      expect(
        await progress.getExploredTopics(),
        containsAll(<String>['leaves', 'roots']),
      );
    });

    test('goToTab only notifies when the index changes', () async {
      final controller = buildController();
      await controller.init();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.goToTab(1);
      expect(controller.tab, 1);
      expect(notifications, 1);

      controller.goToTab(1);
      expect(notifications, 1);
    });
  });

  group('AppController session lifecycle', () {
    test('continueAsGuest resets stored academic state', () async {
      final controller = buildController();
      await controller.init();

      await controller.continueAsGuest();

      expect(controller.isAuthenticated, isFalse);
      expect(controller.hasCompletedWelcome, isTrue);
      expect(controller.completedModules, isEmpty);
      expect(controller.quizScore, isNull);
      expect(controller.certificate, isNull);
    });

    test('activateProfile loads progress for the new profile', () async {
      final controller = buildController(
        progressService: FakeProgressService(completedModules: <int>{1}),
      );
      await controller.init();

      await controller.activateProfile(testUser);

      expect(controller.isAuthenticated, isTrue);
      expect(controller.profile?.id, testUser.id);
      expect(controller.completedModules, contains(1));
    });

    test('signOut clears the session and cached progress', () async {
      final progress = FakeProgressService(
        completedModules: <int>{1, 2},
        quizScore: 85,
        exploredTopics: <String>{'leaves'},
      );
      final auth = FakeAuthService(initialUser: testUser);
      final controller = buildController(
        authService: auth,
        progressService: progress,
      );
      await controller.init();

      await controller.signOut();

      expect(controller.isAuthenticated, isFalse);
      expect(controller.completedModules, isEmpty);
      expect(controller.quizScore, isNull);
      expect(controller.exploredTopics, isEmpty);
      expect(auth.signOutCalls, 1);
    });

    test('updateProfileName fails without a profile and updates when present',
        () async {
      final controller = buildController();
      await controller.init();
      await expectLater(
        controller.updateProfileName('Tidak Ada'),
        throwsA(isA<Exception>()),
      );

      final authController = buildController(
        authService: FakeAuthService(initialUser: testUser),
      );
      await authController.init();
      final updated = await authController.updateProfileName('  Rani  ');

      expect(updated.name, 'Rani');
      expect(authController.profile?.name, 'Rani');
    });
  });
}
