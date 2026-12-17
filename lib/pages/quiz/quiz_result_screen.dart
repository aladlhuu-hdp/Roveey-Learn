import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/quiz_question.dart';
import '../../widgets/common/eyebrow.dart';
import 'widgets/quiz_result_sections.dart';

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.result,
    required this.isPreTest,
    required this.onComplete,
    this.questions = const <QuizQuestion>[],
  });

  final QuizSubmitResult result;
  final bool isPreTest;
  final VoidCallback onComplete;
  final List<QuizQuestion> questions;

  @override
  Widget build(BuildContext context) {
    final passed = result.isPassed;
    final percentage = result.score;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderGreenSoft, width: 4),
                  ),
                  child: Icon(
                    passed ? Icons.emoji_events_rounded : Icons.spa_rounded,
                    color: AppColors.forest,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 22),
                Eyebrow(
                  label: isPreTest
                      ? 'PRE-TEST SELESAI'
                      : (result.quizType == 'module' ? 'HASIL KUIS MODUL' : 'HASIL EVALUASI'),
                ),
                const SizedBox(height: 8),
                Text(
                  isPreTest
                      ? 'Nilai awal tersimpan.'
                      : (result.quizType == 'module'
                          ? (passed ? 'Kuis Modul Lulus!' : 'Terus Bertumbuh.')
                          : (passed ? 'Pemahamanmu semakin kuat.' : 'Terus bertumbuh.')),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  isPreTest
                      ? 'Hasil ini menjadi acuan sebelum perjalanan belajar dimulai.'
                      : (result.quizType == 'module'
                          ? (passed
                              ? 'Selamat! Nilai Anda memenuhi standar (>= 80%). Silakan tuntaskan modul.'
                              : 'Nilai belum mencapai syarat kelulusan 80%. Tinjau kembali materi lalu coba lagi.')
                          : (passed
                              ? 'Selamat! Kamu telah mencapai standar kelulusan asesmen.'
                              : 'Tinjau kembali materi pembelajaran, lalu coba lagi.')),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 22),
                QuizScoreSummaryCard(
                  percentage: percentage,
                  correctAnswers: result.correctAnswers,
                  totalQuestions: result.totalQuestions,
                  isPreTest: isPreTest,
                  passed: passed,
                ),
                if (result.evaluations.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 24),
                  QuizEvaluationList(
                    evaluations: result.evaluations,
                    questions: questions,
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onComplete,
                    child: Text(isPreTest ? 'Mulai perjalanan belajar' : 'Simpan hasil & kembali'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
