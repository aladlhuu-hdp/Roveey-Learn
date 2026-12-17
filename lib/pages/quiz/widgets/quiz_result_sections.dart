import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/quiz_question.dart';

class QuizScoreSummaryCard extends StatelessWidget {
  const QuizScoreSummaryCard({
    super.key,
    required this.percentage,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.isPreTest,
    required this.passed,
  });

  final int percentage;
  final int correctAnswers;
  final int totalQuestions;
  final bool isPreTest;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$percentage%',
            style: const TextStyle(
              color: AppColors.forest,
              fontWeight: FontWeight.w600,
              fontSize: 44,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$correctAnswers dari $totalQuestions jawaban benar',
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 8,
              color: AppColors.accentMint,
              backgroundColor: AppColors.line,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isPreTest
                ? 'SKOR AWAL · EVALUASI SERVER'
                : passed
                    ? 'STATUS: LULUS (>= 80%)'
                    : 'STATUS: BELUM LULUS (MINIMAL 80%)',
            style: TextStyle(
              color: passed ? AppColors.forest : AppColors.errorDark,
              fontWeight: FontWeight.w600,
              fontSize: 10.5,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class QuizEvaluationList extends StatelessWidget {
  const QuizEvaluationList({
    super.key,
    required this.evaluations,
    required this.questions,
  });

  final List<QuizEvaluation> evaluations;
  final List<QuizQuestion> questions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Pembahasan dari Server',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        ...List<Widget>.generate(evaluations.length, (index) {
          final eval = evaluations[index];
          final question = questions.cast<QuizQuestion?>().firstWhere(
                (q) => q?.id == eval.questionId,
                orElse: () => null,
              );

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: eval.isCorrect ? AppColors.evalCorrectBg : AppColors.evalWrongBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: eval.isCorrect ? AppColors.leaf : AppColors.errorBorder,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      eval.isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: eval.isCorrect ? AppColors.leaf : AppColors.errorDark,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question?.questionText ?? 'Soal ${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (eval.explanation.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    eval.explanation,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}
