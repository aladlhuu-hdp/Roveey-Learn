@Tags(<String>['live'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/core/utils/app_error_mapper.dart';
import 'package:rooveylearn/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'live_backend.dart';

const String _password = 'RahasiaUji123';

Matcher _postgrestCode(String code) =>
    throwsA(isA<PostgrestException>().having((e) => e.code, 'code', code));

/// Satu peserta uji dengan service produksi yang terhubung ke backend asli.
class _Learner {
  _Learner() : client = LiveBackend.newClient() {
    auth = SupabaseAuthService(client);
    progress = SupabaseProgressService(client);
    repository = SupabaseLearningRepository(client);
  }

  final SupabaseClient client;
  final String email = LiveBackend.uniqueEmail('live');
  late final SupabaseAuthService auth;
  late final SupabaseProgressService progress;
  late final SupabaseLearningRepository repository;
  late UserProfile profile;

  Future<void> register([String name = 'Peserta Live']) async {
    profile = await auth.register(name: name, email: email, password: _password);
  }

  /// Mengirim lembar kosong; server menilai 0 dan mengembalikan kunci jawaban.
  Future<List<Map<String, dynamic>>> answerKey(String type, [int? moduleId]) async {
    final result = await progress.submitQuiz(
      quizType: type,
      moduleId: moduleId,
      answers: const <Map<String, dynamic>>[],
    );
    expect(result.score, 0);
    return <Map<String, dynamic>>[
      for (final e in result.evaluations)
        <String, dynamic>{
          'question_id': e.questionId,
          'selected_option': e.correctOptionIndex,
        },
    ];
  }

  Future<void> passModule(int id) async {
    final key = await answerKey('module', id);
    final result =
        await progress.submitQuiz(quizType: 'module', moduleId: id, answers: key);
    expect(result.isPassed, isTrue);
    final response = await progress.completeModule(id);
    expect(response['success'], isTrue);
  }

  Future<void> passAllModules() async {
    for (var id = 1; id <= 5; id++) {
      await passModule(id);
    }
  }
}

void main() {
  final skip = LiveBackend.skipReason;
  final learners = <_Learner>[];

  _Learner newLearner() {
    final learner = _Learner();
    learners.add(learner);
    return learner;
  }

  tearDown(() async {
    for (final learner in learners) {
      await learner.client.dispose();
    }
    learners.clear();
  });

  group('Konten (anon)', () {
    test('5 modul, materi, dan bank soal terbaca dari database', () async {
      final guest = newLearner();
      // Query langsung: getModules() punya fallback lokal yang dapat menutupi kegagalan.
      final rows = await guest.client.from('learning_modules').select('id');
      expect(rows, hasLength(5));

      final modules = await guest.repository.getModules();
      expect(modules.map((m) => m.orderIndex), <int>[1, 2, 3, 4, 5]);
      for (final module in modules) {
        expect(await guest.repository.getMaterialsForModule(module.id), isNotEmpty);
        expect(
          await guest.repository.getQuizQuestions(quizType: 'module', moduleId: module.id),
          hasLength(3),
        );
      }
      expect(await guest.repository.getQuizQuestions(quizType: 'pretest'), hasLength(5));
      expect(await guest.repository.getQuizQuestions(quizType: 'final'), hasLength(10));
    });

    test('kunci jawaban dan RPC privat tertutup untuk tamu', () async {
      final guest = newLearner();
      await expectLater(
        guest.client.from('quiz_answers').select(),
        _postgrestCode('42501'),
      );
      await expectLater(guest.progress.completeModule(1), _postgrestCode('42501'));
      await expectLater(guest.progress.issueCertificate(), _postgrestCode('42501'));
    });
  }, skip: skip);

  group('Autentikasi', () {
    test('registrasi membuat akun, sesi, dan baris profiles lewat trigger', () async {
      final user = newLearner();
      await user.register('  Budi Pesisir ');
      expect(user.client.auth.currentSession, isNotNull);

      final row = await user.client.from('profiles').select().single();
      expect(row['id'], user.profile.id);
      expect(row['name'], 'Budi Pesisir');
    });

    test('email terdaftar dan kata sandi salah memberi pesan yang tepat', () async {
      final user = newLearner();
      await user.register();
      final other = newLearner();

      Object? duplicate;
      try {
        await other.auth.register(name: 'Lain', email: user.email, password: _password);
      } catch (e) {
        duplicate = e;
      }
      expect(duplicate, isA<AuthException>());
      expect(AppErrorMapper.toUserMessage(duplicate!), contains('sudah terdaftar'));

      Object? wrong;
      try {
        await other.auth.signIn(email: user.email, password: 'SalahBanget1');
      } catch (e) {
        wrong = e;
      }
      expect(wrong, isA<AuthException>());
      expect(AppErrorMapper.toUserMessage(wrong!), contains('tidak cocok'));
    });

    test('profil dibaca dari tabel profiles, bukan dari metadata auth', () async {
      final user = newLearner();
      await user.register('Nama Awal');
      // Hanya tabel yang diubah; metadata auth tetap "Nama Awal".
      await user.client
          .from('profiles')
          .update(<String, dynamic>{'name': 'Nama Tabel'}).eq('id', user.profile.id);

      final current = await user.auth.currentProfile();
      expect(current!.name, 'Nama Tabel');
      expect(current.email, user.email);

      final device2 = newLearner();
      final signedIn = await device2.auth.signIn(email: user.email, password: _password);
      expect(signedIn.name, 'Nama Tabel');
    });

    test('ubah nama tersimpan dan logout mengakhiri sesi', () async {
      final user = newLearner();
      await user.register();
      await user.auth.updateName(user.profile, 'Nama Baru');
      final row = await user.client.from('profiles').select('name').single();
      expect(row['name'], 'Nama Baru');

      await user.auth.signOut();
      expect(await user.auth.currentProfile(), isNull);
      await expectLater(user.progress.completeModule(1), _postgrestCode('42501'));
    });
  }, skip: skip);

  group('Alur belajar', () {
    test('urutan modul dan kelulusan kuis ditegakkan server', () async {
      final user = newLearner();
      await user.register();

      await expectLater(user.progress.completeModule(2), _postgrestCode('P0001'));
      await expectLater(user.progress.completeModule(1), _postgrestCode('P0004'));

      // 2 dari 3 benar = 67%, di bawah ambang 80%.
      final key = await user.answerKey('module', 1);
      final failed = await user.progress.submitQuiz(
        quizType: 'module',
        moduleId: 1,
        answers: key.take(2).toList(),
      );
      expect(failed.score, 67);
      expect(failed.isPassed, isFalse);
      await expectLater(user.progress.completeModule(1), _postgrestCode('P0004'));

      await user.passModule(1);
      final data = await user.progress.loadProgress(user.profile);
      expect(data.completedModules, <int>{1});
    });

    test('pre-test tersimpan dan dimuat ulang', () async {
      final user = newLearner();
      await user.register();
      final questions = await user.repository.getQuizQuestions(quizType: 'pretest');
      final result = await user.progress.submitQuiz(
        quizType: 'pretest',
        answers: <Map<String, dynamic>>[
          for (final q in questions)
            <String, dynamic>{'question_id': q.id, 'selected_option': 0},
        ],
      );
      final data = await user.progress.loadProgress(user.profile);
      expect(data.preTestScore, result.score);
    });

    test('asesmen akhir, sertifikat, dan verifikasi publik', () async {
      final user = newLearner();
      await user.register('Siti Mangrove');

      await expectLater(user.answerKey('final'), _postgrestCode('P0001'));
      await user.passAllModules();
      await expectLater(user.progress.issueCertificate(), _postgrestCode('P0001'));

      final key = await user.answerKey('final');
      final result = await user.progress.submitQuiz(
        quizType: 'final',
        answers: key.take(8).toList(),
      );
      expect(result.score, 80);
      expect(result.isPassed, isTrue);

      final certificate = await user.progress.issueCertificate();
      expect(certificate.certificateNumber, matches(r'^ROOVEY-\d{8}-[0-9A-F]{6}$'));
      expect(certificate.participantName, 'Siti Mangrove');
      expect(certificate.finalScore, 80);

      final again = await user.progress.issueCertificate();
      expect(again.certificateNumber, certificate.certificateNumber);

      // Perangkat lain memuat progres yang sama dari server.
      final device2 = newLearner();
      final profile = await device2.auth.signIn(email: user.email, password: _password);
      final data = await device2.progress.loadProgress(profile);
      expect(data.completedModules, <int>{1, 2, 3, 4, 5});
      expect(data.quizScore, 80);
      expect(data.certificate!.certificateNumber, certificate.certificateNumber);

      final guest = newLearner();
      final public = await guest.repository.verifyCertificate(certificate.certificateNumber);
      expect(public['valid'], isTrue);
      expect(public['participant_name'], 'Siti Mangrove');
      expect(public.keys, isNot(contains('user_id')));
      final bogus = await guest.repository.verifyCertificate('ROOVEY-00000000-XXXXXX');
      expect(bogus['valid'], isFalse);
    });

    test('percobaan asesmen akhir ke-4 dalam 24 jam ditolak', () async {
      final user = newLearner();
      await user.register();
      await user.passAllModules();
      for (var i = 0; i < 3; i++) {
        await user.answerKey('final');
      }
      await expectLater(user.answerKey('final'), _postgrestCode('P0003'));
    });
  }, skip: skip);

  test('server tidak terjangkau memberi pesan koneksi', () async {
    final client = SupabaseClient('http://127.0.0.1:1', 'offline');
    addTearDown(client.dispose);
    Object? error;
    try {
      await SupabaseAuthService(client).signIn(email: 'a@b.test', password: _password);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    expect(AppErrorMapper.toUserMessage(error!), contains('Gagal terhubung ke server'));
  }, skip: skip);

  group('Simulasi dan isolasi data', () {
    test('keempat jenis simulasi tersimpan', () async {
      const types = <String>[
        'decision_making',
        'planting_sequence',
        'sequence_diagnostic',
        'refractometer_calibration',
      ];
      final user = newLearner();
      await user.register();
      for (final type in types) {
        // Service menelan error insert, jadi hasilnya harus dicek di tabel.
        await user.progress.recordSimulationAttempt(simulationType: type, isSuccess: true);
      }
      final rows = await user.client.from('simulation_attempts').select('simulation_type');
      expect(rows.map((r) => r['simulation_type']), unorderedEquals(types));
    });

    test('pengguna lain tidak dapat membaca atau memalsukan data', () async {
      final a = newLearner();
      await a.register();
      await a.passModule(1);
      final b = newLearner();
      await b.register();

      for (final table in <String>['user_module_progress', 'assessment_results']) {
        expect(await b.client.from(table).select().eq('user_id', a.profile.id), isEmpty);
      }
      expect(await b.client.from('profiles').select().eq('id', a.profile.id), isEmpty);

      await expectLater(
        b.client.from('user_module_progress').insert(<String, dynamic>{
          'user_id': b.profile.id,
          'module_id': 1,
          'status': 'completed',
        }),
        _postgrestCode('42501'),
      );
      await expectLater(
        b.client.from('assessment_results').insert(<String, dynamic>{
          'user_id': b.profile.id,
          'assessment_type': 'final',
          'score': 100,
          'total_questions': 10,
          'correct_answers': 10,
          'is_passed': true,
        }),
        _postgrestCode('42501'),
      );
    });
  }, skip: skip);
}
