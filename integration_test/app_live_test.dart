import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rooveylearn/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../test/live/live_backend.dart';

const String _password = 'RahasiaUji123';

/// Naikkan pada emulator tanpa akselerasi hardware.
const int _waitSeconds = int.fromEnvironment('LIVE_TEST_WAIT_SECONDS', defaultValue: 60);

SupabaseClient get _db => Supabase.instance.client;

/// Menunggu respons jaringan nyata. `pumpAndSettle` tidak dipakai karena
/// MangroveScene menjalankan animasi berulang.
Future<void> _waitFor(WidgetTester tester, Finder finder, {int seconds = _waitSeconds}) async {
  final deadline = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  final visible = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .take(30)
      .join(' | ');
  fail('Tidak muncul dalam $seconds detik: $finder\nTeks di layar: $visible');
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await _settle(tester);
  await tester.tap(finder.first);
  await _settle(tester);
}

/// Menggulir daftar lazy pada rute teratas sampai [finder] terbangun, lalu mengetuk.
Future<void> _scrollTap(WidgetTester tester, Finder finder, {double delta = 250}) async {
  final scrollable = find
      .byWidgetPredicate(
        (w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical,
      )
      .hitTestable();
  await _waitFor(tester, scrollable);
  await tester.scrollUntilVisible(finder, delta, scrollable: scrollable.last);
  await _tap(tester, finder);
}

/// Tombol kembali Android (sistem), bukan tombol di AppBar.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _settle(tester);
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final target = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(target.first);
  await tester.tap(target.first);
  await _settle(tester);
  await tester.enterText(target.first, value);
  await _settle(tester);
  final controller = tester.widget<TextFormField>(target.first).controller!;
  expect(controller.text, value, reason: 'Isi kolom $label');
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await _tap(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
}

/// Kunci jawaban didapat dari evaluasi server atas lembar kosong (nilai 0).
Future<Map<String, int>> _answerKey(String type, [int? moduleId]) async {
  final response = await _db.rpc(
    'submit_quiz',
    params: <String, dynamic>{
      'p_quiz_type': type,
      'p_module_id': moduleId,
      'p_answers': <Object>[],
    },
  ) as Map;
  return <String, int>{
    for (final e in response['evaluations'] as List)
      (e as Map)['question_text'] as String: e['correct_option_index'] as int,
  };
}

/// Menjawab kuis lewat UI. [key] null berarti selalu memilih opsi pertama.
Future<void> _answerQuiz(WidgetTester tester, String type, int? moduleId,
    Map<String, int>? key) async {
  final repository = app.SupabaseLearningRepository();
  final questions = await repository.getQuizQuestions(quizType: type, moduleId: moduleId);
  for (var i = 0; i < questions.length; i++) {
    final q = questions[i];
    await _waitFor(tester, find.text('${i + 1} dari ${questions.length}'));
    final option = q.options[key == null ? 0 : key[q.questionText]!];
    await _scrollTap(tester, find.text(option), delta: 150);
    final last = i == questions.length - 1;
    await _scrollTap(
      tester,
      find.text(last ? 'Kirim Jawaban' : 'Pertanyaan Berikutnya'),
      delta: 150,
    );
  }
}

Future<void> _finishResult(WidgetTester tester, String button) async {
  await _waitFor(tester, find.text(button));
  await _tap(tester, find.text(button));
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('perjalanan peserta penuh terhadap Supabase asli', (tester) async {
    final email = LiveBackend.uniqueEmail('e2e');
    // Mulai dari instalasi bersih: buang sesi dan preferensi run sebelumnya.
    await (await SharedPreferences.getInstance()).clear();
    await app.main();
    await _waitFor(tester, find.text('Buat akun'));

    // 1. Registrasi lewat formulir.
    await _tap(tester, find.text('Buat akun'));
    await _waitFor(tester, find.text('Ulangi kata sandi'));
    await _enter(tester, 'Nama lengkap', 'Rani Bakau');
    await _enter(tester, 'Email', email);
    await _enter(tester, 'Kata sandi', _password);
    await _enter(tester, 'Ulangi kata sandi', _password);
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester);
    await _scrollTap(tester, find.widgetWithText(FilledButton, 'Buat akun'));
    await _waitFor(tester, find.text('Halo, Rani'));
    final userId = _db.auth.currentUser!.id;
    expect((await _db.from('profiles').select('name').single())['name'], 'Rani Bakau');

    // 2. Modul belum boleh selesai sebelum kuis lulus (ditolak server, P0004).
    await _openTab(tester, 'Belajar');
    final modules = await app.SupabaseLearningRepository().getModules();
    await _scrollTap(tester, find.text(modules.first.title));
    await _scrollTap(tester, find.text('Selesaikan Modul'));
    await _waitFor(tester, find.text('Gagal Menyelesaikan Modul'));
    expect(find.textContaining('Kuis modul belum lulus'), findsOneWidget);
    await _tap(tester, find.text('Mengerti'));
    await _back(tester);
    await _settle(tester);

    // 3. Kelima modul: kuis lulus lewat UI, lalu modul ditandai selesai.
    for (final module in modules) {
      final key = await _answerKey('module', module.id);
      await _scrollTap(tester, find.text(module.title));
      await _scrollTap(tester, find.text('Mulai Kuis Modul'));
      await _answerQuiz(tester, 'module', module.id, key);
      await _waitFor(tester, find.text('Kuis Modul Lulus!'));
      await _finishResult(tester, 'Simpan hasil & kembali');
      await _scrollTap(tester, find.text('Selesaikan Modul'));
      await _scrollTap(tester, find.text('Lanjutkan belajar'));
    }
    final done = await _db
        .from('user_module_progress')
        .select('module_id')
        .eq('user_id', userId)
        .eq('status', 'completed');
    expect(done, hasLength(5));

    // 4. Simulasi refraktometer tercatat di database.
    await _scrollTap(tester, find.text('Kalibrasi refraktometer'));
    await _scrollTap(tester, find.text('32 PSU'));
    await _tap(tester, find.text('Konfirmasi salinitas'));
    await _settle(tester);
    final simulations = await _db.from('simulation_attempts').select('simulation_type');
    expect(simulations.single['simulation_type'], 'refractometer_calibration');
    await _back(tester);
    await _settle(tester);

    // 5. Asesmen akhir lewat UI, sertifikat terbit otomatis.
    final finalKey = await _answerKey('final');
    await _scrollTap(tester, find.text('Kuis akhir'), delta: -250);
    await _answerQuiz(tester, 'final', null, finalKey);
    await _waitFor(tester, find.text('Pemahamanmu semakin kuat.'));
    await _finishResult(tester, 'Simpan hasil & kembali');
    final certificate =
        await _db.from('certificates').select('certificate_number, final_score').single();
    expect(certificate['final_score'], 100);

    await _openTab(tester, 'Progres');
    await _waitFor(tester, find.text('100%'));

    // 6. Aplikasi dibangun ulang: sesi dan progres dipulihkan dari server.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const app.RooveyLearnApp());
    await _waitFor(tester, find.text('Halo, Rani'));
    await _openTab(tester, 'Progres');
    await _waitFor(tester, find.text('100%'));

    // 7. Keluar lewat layar profil, lalu login salah dan benar.
    await _openTab(tester, 'Beranda');
    await _tap(tester, find.byTooltip('Profil'));
    await _scrollTap(tester, find.text('Keluar dari akun'));
    await _settle(tester);
    expect(_db.auth.currentSession, isNull);
    await _waitFor(tester, find.text('Halo, Penjaga Pesisir'));

    await _tap(tester, find.byTooltip('Profil'));
    await _enter(tester, 'Email', email);
    await _enter(tester, 'Kata sandi', 'SalahBanget1');
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester);
    await _scrollTap(tester, find.widgetWithText(FilledButton, 'Masuk'));
    await _waitFor(tester, find.textContaining('tidak cocok'));
    await _enter(tester, 'Kata sandi', _password);
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester);
    await _scrollTap(tester, find.widgetWithText(FilledButton, 'Masuk'), delta: -150);
    await _waitFor(tester, find.text('Halo, Rani'));
    await _openTab(tester, 'Progres');
    await _waitFor(tester, find.text('100%'));
  }, skip: LiveBackend.skipReason != null, timeout: const Timeout(Duration(minutes: 90)));
}
