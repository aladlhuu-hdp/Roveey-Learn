import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/models/explorer_topic.dart';
import 'package:rooveylearn/models/learning_module.dart';
import 'package:rooveylearn/models/protocol_step.dart';
import 'package:rooveylearn/models/quiz_question.dart';
import 'package:rooveylearn/models/user_profile.dart';
import 'package:rooveylearn/services/progress_service.dart';

void main() {
  group('QuizQuestion.fromJson', () {
    test('parses a complete payload', () {
      final question = QuizQuestion.fromJson(<String, dynamic>{
        'id': 'q-1',
        'quiz_type': 'module',
        'module_id': 2,
        'question_text': 'Apa fungsi akar mangrove?',
        'options': <String>['A', 'B', 'C'],
        'order_index': 3,
        'is_active': false,
      });

      expect(question.id, 'q-1');
      expect(question.quizType, 'module');
      expect(question.moduleId, 2);
      expect(question.questionText, 'Apa fungsi akar mangrove?');
      expect(question.options, <String>['A', 'B', 'C']);
      expect(question.orderIndex, 3);
      expect(question.isActive, isFalse);
      expect(question.question, question.questionText);
      expect(question.answers, question.options);
    });

    test('applies defaults for missing fields', () {
      final question = QuizQuestion.fromJson(<String, dynamic>{});

      expect(question.id, '');
      expect(question.quizType, 'module');
      expect(question.moduleId, isNull);
      expect(question.questionText, '');
      expect(question.options, isEmpty);
      expect(question.orderIndex, 1);
      expect(question.isActive, isTrue);
    });

    test('treats non-list options as empty', () {
      final question = QuizQuestion.fromJson(<String, dynamic>{
        'options': 'not-a-list',
      });
      expect(question.options, isEmpty);
    });
  });

  group('QuizEvaluation.fromJson', () {
    test('parses evaluation details', () {
      final evaluation = QuizEvaluation.fromJson(<String, dynamic>{
        'question_id': 'q-1',
        'selected_option': 2,
        'correct_option_index': 2,
        'is_correct': true,
        'explanation': 'Benar.',
      });

      expect(evaluation.questionId, 'q-1');
      expect(evaluation.selectedOption, 2);
      expect(evaluation.correctOptionIndex, 2);
      expect(evaluation.isCorrect, isTrue);
      expect(evaluation.explanation, 'Benar.');
    });

    test('applies defaults for missing fields', () {
      final evaluation = QuizEvaluation.fromJson(<String, dynamic>{});
      expect(evaluation.questionId, '');
      expect(evaluation.selectedOption, isNull);
      expect(evaluation.correctOptionIndex, 0);
      expect(evaluation.isCorrect, isFalse);
      expect(evaluation.explanation, '');
    });
  });

  group('QuizSubmitResult.fromJson', () {
    test('parses result with evaluations', () {
      final result = QuizSubmitResult.fromJson(<String, dynamic>{
        'assessment_id': 'a-1',
        'quiz_type': 'final',
        'module_id': null,
        'score': 80,
        'total_questions': 5,
        'correct_answers': 4,
        'is_passed': true,
        'attempt_number': 2,
        'evaluations': <Map<String, dynamic>>[
          <String, dynamic>{
            'question_id': 'q-1',
            'selected_option': 1,
            'correct_option_index': 1,
            'is_correct': true,
            'explanation': 'Tepat.',
          },
        ],
      });

      expect(result.assessmentId, 'a-1');
      expect(result.quizType, 'final');
      expect(result.moduleId, isNull);
      expect(result.score, 80);
      expect(result.totalQuestions, 5);
      expect(result.correctAnswers, 4);
      expect(result.isPassed, isTrue);
      expect(result.attemptNumber, 2);
      expect(result.evaluations, hasLength(1));
      expect(result.evaluations.first.isCorrect, isTrue);
    });

    test('filters non-map evaluation entries', () {
      final result = QuizSubmitResult.fromJson(<String, dynamic>{
        'evaluations': <dynamic>[
          <String, dynamic>{'question_id': 'q-1', 'is_correct': true},
          'invalid',
          42,
        ],
      });

      expect(result.evaluations, hasLength(1));
    });

    test('applies defaults for missing fields', () {
      final result = QuizSubmitResult.fromJson(<String, dynamic>{});
      expect(result.assessmentId, '');
      expect(result.quizType, '');
      expect(result.score, 0);
      expect(result.totalQuestions, 0);
      expect(result.correctAnswers, 0);
      expect(result.isPassed, isFalse);
      expect(result.attemptNumber, 1);
      expect(result.evaluations, isEmpty);
    });
  });

  test('QuizAnswerSubmission serialises to RPC payload', () {
    const submission =
        QuizAnswerSubmission(questionId: 'q-9', selectedOption: 3);
    expect(
      submission.toJson(),
      <String, dynamic>{'question_id': 'q-9', 'selected_option': 3},
    );
  });

  group('LearningModule.fromJson', () {
    test('parses a complete payload including objectives', () {
      final module = LearningModule.fromJson(<String, dynamic>{
        'id': 3,
        'order_index': 3,
        'title': 'Penanaman',
        'subtitle': 'Sub',
        'description': 'Desc',
        'takeaway': 'Take',
        'learning_objectives': <String>['o1', 'o2'],
        'duration_text': '8 menit',
        'icon_name': 'grass_rounded',
        'status': 'published',
      });

      expect(module.id, 3);
      expect(module.orderIndex, 3);
      expect(module.title, 'Penanaman');
      expect(module.learningObjectives, <String>['o1', 'o2']);
      expect(module.duration, '8 menit');
      expect(module.icon, Icons.grass_rounded);
      expect(module.iconName, 'grass_rounded');
    });

    test('ignores non-list objectives and falls back duration', () {
      final fromDuration = LearningModule.fromJson(<String, dynamic>{
        'learning_objectives': 'not-a-list',
        'duration': '12 menit',
      });
      expect(fromDuration.learningObjectives, isEmpty);
      expect(fromDuration.duration, '12 menit');

      final fallback = LearningModule.fromJson(<String, dynamic>{});
      expect(fallback.duration, '5 menit');
      expect(fallback.status, 'published');
      expect(fallback.orderIndex, 1);
      expect(fallback.icon, Icons.menu_book_rounded);
    });

    test('maps every known icon name', () {
      const expected = <String, IconData>{
        'spa_rounded': Icons.spa_rounded,
        'public_rounded': Icons.public_rounded,
        'grass_rounded': Icons.grass_rounded,
        'volunteer_activism_rounded': Icons.volunteer_activism_rounded,
        'fact_check_rounded': Icons.fact_check_rounded,
      };

      expected.forEach((name, icon) {
        final module = LearningModule.fromJson(<String, dynamic>{
          'icon_name': name,
        });
        expect(module.icon, icon, reason: name);
      });
    });
  });

  group('LearningMaterial.fromJson', () {
    test('parses a complete payload', () {
      final material = LearningMaterial.fromJson(<String, dynamic>{
        'id': 'm-1',
        'module_id': 2,
        'title': 'Materi',
        'content': 'Isi',
        'takeaway': 'Inti',
        'media_type': 'video',
        'media_url': 'https://example.com',
        'order_index': 2,
        'status': 'draft',
      });

      expect(material.id, 'm-1');
      expect(material.moduleId, 2);
      expect(material.takeaway, 'Inti');
      expect(material.mediaType, 'video');
      expect(material.mediaUrl, 'https://example.com');
      expect(material.orderIndex, 2);
      expect(material.status, 'draft');
    });

    test('applies defaults for missing fields', () {
      final material = LearningMaterial.fromJson(<String, dynamic>{});
      expect(material.id, '');
      expect(material.moduleId, 0);
      expect(material.takeaway, isNull);
      expect(material.mediaType, 'text');
      expect(material.mediaUrl, isNull);
      expect(material.orderIndex, 1);
      expect(material.status, 'published');
    });
  });

  group('Default content catalog', () {
    test('ships five ordered modules', () {
      expect(defaultLearningModules, hasLength(5));
      expect(learningModules, same(defaultLearningModules));
      for (var i = 0; i < defaultLearningModules.length; i++) {
        expect(defaultLearningModules[i].id, i + 1);
        expect(defaultLearningModules[i].orderIndex, i + 1);
        expect(defaultLearningModules[i].learningObjectives, isNotEmpty);
      }
    });

    test('explorer topics use unique ids and normalised coordinates', () {
      expect(explorerTopics, hasLength(5));
      expect(
        explorerTopics.map((topic) => topic.id).toSet(),
        hasLength(explorerTopics.length),
      );
      for (final topic in explorerTopics) {
        expect(topic.x, inInclusiveRange(0.0, 1.0));
        expect(topic.y, inInclusiveRange(0.0, 1.0));
        expect(topic.title, isNotEmpty);
      }
    });

    test('planting protocol uses ids 0..3 in order', () {
      expect(correctPlantingSteps, hasLength(4));
      expect(
        correctPlantingSteps.map((step) => step.id).toList(),
        <int>[0, 1, 2, 3],
      );
    });
  });

  group('UserProfile', () {
    test('toMap trims name and lowercases email', () {
      const profile = UserProfile(
        id: 'u-1',
        name: '  Budi  ',
        email: '  BUDI@Pesisir.ORG ',
        createdAt: '2026-01-01',
      );

      expect(profile.toMap(), <String, dynamic>{
        'id': 'u-1',
        'name': 'Budi',
        'email': 'budi@pesisir.org',
        'createdAt': '2026-01-01',
      });
    });

    test('fromMap handles camelCase and snake_case timestamps', () {
      final camel = UserProfile.fromMap(<String, dynamic>{
        'id': 'u-1',
        'name': 'Budi',
        'email': 'budi@pesisir.org',
        'createdAt': '2026-01-01',
      });
      expect(camel.createdAt, '2026-01-01');

      final snake = UserProfile.fromMap(<String, dynamic>{
        'created_at': '2026-02-02',
      });
      expect(snake.createdAt, '2026-02-02');
      expect(snake.id, '');
    });

    test('copyWith replaces only provided fields', () {
      const profile = UserProfile(
        id: 'u-1',
        name: 'Budi',
        email: 'budi@pesisir.org',
        createdAt: '2026-01-01',
      );
      final updated = profile.copyWith(name: 'Siti');
      expect(updated.name, 'Siti');
      expect(updated.id, 'u-1');
      expect(updated.email, 'budi@pesisir.org');
    });

    test('storageId falls back to normalised email when id is empty', () {
      const withId = UserProfile(
        id: 'u-1',
        name: 'Budi',
        email: 'budi@pesisir.org',
        createdAt: '2026-01-01',
      );
      const withoutId = UserProfile(
        name: 'Budi',
        email: '  BUDI@Pesisir.ORG ',
        createdAt: '2026-01-01',
      );

      expect(withId.storageId, 'u-1');
      expect(withoutId.storageId, 'budi@pesisir.org');
    });
  });

  group('CertificateData.fromJson', () {
    test('parses certificate response', () {
      final certificate = CertificateData.fromJson(<String, dynamic>{
        'certificate_id': 'c-1',
        'certificate_number': 'ROOVEY-20261018-7F8A1B',
        'participant_name': 'Rani',
        'program_name': 'Dasar Pengelolaan Mangrove',
        'final_score': 85,
        'issued_at': '2026-10-18T10:00:00Z',
      });

      expect(certificate.certificateId, 'c-1');
      expect(certificate.certificateNumber, startsWith('ROOVEY-20261018-'));
      expect(certificate.participantName, 'Rani');
      expect(certificate.finalScore, 85);
      expect(certificate.programName, 'Dasar Pengelolaan Mangrove');
    });

    test('falls back to id field and default program name', () {
      final certificate = CertificateData.fromJson(<String, dynamic>{
        'id': 'c-2',
      });

      expect(certificate.certificateId, 'c-2');
      expect(certificate.certificateNumber, '');
      expect(certificate.programName, 'Dasar Pengelolaan Mangrove');
      expect(certificate.finalScore, 0);
    });
  });
}
