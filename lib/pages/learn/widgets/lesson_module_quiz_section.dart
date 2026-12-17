import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/quiz_question.dart';
import '../../../widgets/common/eyebrow.dart';
import '../../../widgets/common/feedback_card.dart';
import '../../../widgets/common/selectable_option_tile.dart';

class LessonModuleQuizSection extends StatelessWidget {
  const LessonModuleQuizSection({
    super.key,
    required this.sectionNumber,
    required this.questions,
    required this.hasPassedModuleQuiz,
    required this.selectedAnswer,
    required this.quizResult,
    required this.isSubmitting,
    required this.onOpenMultiQuestionQuiz,
    required this.onSelectInlineAnswer,
    required this.onSubmitInlineQuiz,
  });

  final int sectionNumber;
  final List<QuizQuestion> questions;
  final bool hasPassedModuleQuiz;
  final int? selectedAnswer;
  final QuizSubmitResult? quizResult;
  final bool isSubmitting;
  final VoidCallback onOpenMultiQuestionQuiz;
  final ValueChanged<int> onSelectInlineAnswer;
  final VoidCallback onSubmitInlineQuiz;

  @override
  Widget build(BuildContext context) {
    final stepLabel = sectionNumber.toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Eyebrow(label: '$stepLabel · UJI PEMAHAMAN'),
        const SizedBox(height: 7),
        if (questions.length > 1)
          _MultiQuestionQuizCard(
            questionCount: questions.length,
            hasPassed: hasPassedModuleQuiz,
            onOpenQuiz: onOpenMultiQuestionQuiz,
          )
        else
          _InlineSingleQuestionQuiz(
            question: questions.first,
            selectedAnswer: selectedAnswer,
            quizResult: quizResult,
            isSubmitting: isSubmitting,
            onSelectAnswer: onSelectInlineAnswer,
            onSubmit: onSubmitInlineQuiz,
          ),
      ],
    );
  }
}

class _MultiQuestionQuizCard extends StatelessWidget {
  const _MultiQuestionQuizCard({
    required this.questionCount,
    required this.hasPassed,
    required this.onOpenQuiz,
  });

  final int questionCount;
  final bool hasPassed;
  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasPassed ? AppColors.leaf : AppColors.line,
          width: hasPassed ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                hasPassed ? Icons.check_circle_rounded : Icons.quiz_rounded,
                color: hasPassed ? AppColors.leaf : AppColors.forest,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kuis Evaluasi Modul ($questionCount Soal)',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              if (hasPassed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.optionSelectedBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'LULUS',
                    style: TextStyle(
                      color: AppColors.leaf,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hasPassed
                ? 'Anda telah memenuhi syarat kelulusan kuis modul ini (>= 80%). Anda dapat mengulanginya atau menyelesaikan modul.'
                : 'Uji pemahaman Anda dari seluruh materi modul. Kerjakan kuis dengan skor minimal 80% untuk dapat menyelesaikan modul.',
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onOpenQuiz,
              icon: Icon(hasPassed ? Icons.refresh_rounded : Icons.play_arrow_rounded),
              label: Text(hasPassed ? 'Ulangi Kuis Modul' : 'Mulai Kuis Modul'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineSingleQuestionQuiz extends StatelessWidget {
  const _InlineSingleQuestionQuiz({
    required this.question,
    required this.selectedAnswer,
    required this.quizResult,
    required this.isSubmitting,
    required this.onSelectAnswer,
    required this.onSubmit,
  });

  final QuizQuestion question;
  final int? selectedAnswer;
  final QuizSubmitResult? quizResult;
  final bool isSubmitting;
  final ValueChanged<int> onSelectAnswer;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final eval = quizResult?.evaluations.isNotEmpty == true
        ? quizResult!.evaluations.first
        : null;
    final isSubmitted = eval != null;
    final isCorrect = eval?.isCorrect ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          question.questionText,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 13),
        ...List<Widget>.generate(question.options.length, (index) {
          final isSelected = selectedAnswer == index;
          final isCorrectOpt = isSubmitted && eval.correctOptionIndex == index;

          OptionVisualState optionState = OptionVisualState.neutral;
          if (isSubmitted) {
            if (isCorrectOpt) {
              optionState = OptionVisualState.correct;
            } else if (isSelected && !isCorrect) {
              optionState = OptionVisualState.wrong;
            }
          } else if (isSelected) {
            optionState = OptionVisualState.selected;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: SelectableOptionTile(
              index: index,
              text: question.options[index],
              state: optionState,
              showCheckWhenCorrect: isSubmitted,
              selectedBackgroundColor: AppColors.optionSelectedBg,
              wrongBackgroundColor: AppColors.optionWrongLessonBg,
              neutralBadgeColor: AppColors.optionBadgeLessonBg,
              padding: 13,
              badgeSize: 28,
              badgeSpacing: 10,
              fontSize: 12.5,
              badgeFontSize: 11,
              checkIconSize: 17,
              onTap: isSubmitted ? null : () => onSelectAnswer(index),
            ),
          );
        }),
        if (quizResult != null) ...<Widget>[
          const SizedBox(height: 4),
          FeedbackCard(
            correct: quizResult!.isPassed,
            message: quizResult!.evaluations.isNotEmpty
                ? quizResult!.evaluations.first.explanation
                : (quizResult!.isPassed
                    ? 'Jawaban tepat!'
                    : 'Belum tepat. Tinjau kembali materi.'),
          ),
          const SizedBox(height: 15),
        ],
        if (quizResult == null && selectedAnswer != null) ...<Widget>[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: isSubmitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Kirim Jawaban'),
            ),
          ),
        ],
      ],
    );
  }
}
