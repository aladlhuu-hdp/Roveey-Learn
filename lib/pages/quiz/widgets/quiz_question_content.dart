import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/quiz_question.dart';
import '../../../widgets/common/eyebrow.dart';
import '../../../widgets/common/selectable_option_tile.dart';

class QuizPromptCard extends StatelessWidget {
  const QuizPromptCard({
    super.key,
    required this.questionNumber,
    required this.questionText,
  });

  final int questionNumber;
  final String questionText;

  @override
  Widget build(BuildContext context) {
    final formattedNumber = questionNumber.toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: AppColors.forestDeep,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PERTANYAAN $formattedNumber',
            style: const TextStyle(
              color: AppColors.accentMint,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            questionText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 15),
          const Row(
            children: <Widget>[
              Icon(Icons.eco_rounded, color: AppColors.accentMint, size: 19),
              SizedBox(width: 7),
              Text(
                'Pilih satu jawaban paling tepat',
                style: TextStyle(color: AppColors.quizPromptSubtext, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuizQuestionContent extends StatelessWidget {
  const QuizQuestionContent({
    super.key,
    required this.eyebrowLabel,
    required this.headlineText,
    required this.question,
    required this.currentIndex,
    required this.totalQuestions,
    required this.selectedOption,
    required this.onSelectOption,
    required this.onNextOrSubmit,
  });

  final String eyebrowLabel;
  final String headlineText;
  final QuizQuestion question;
  final int currentIndex;
  final int totalQuestions;
  final int? selectedOption;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNextOrSubmit;

  @override
  Widget build(BuildContext context) {
    final isAnswered = selectedOption != null;
    final isLast = currentIndex == totalQuestions - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 30),
      children: <Widget>[
        Eyebrow(label: eyebrowLabel),
        const SizedBox(height: 8),
        Text(
          headlineText,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 17),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (currentIndex + (isAnswered ? 1 : 0)) / totalQuestions,
            color: AppColors.accentMint,
            backgroundColor: AppColors.line,
            minHeight: 7,
          ),
        ),
        const SizedBox(height: 25),
        QuizPromptCard(
          questionNumber: currentIndex + 1,
          questionText: question.questionText,
        ),
        const SizedBox(height: 20),
        ...List<Widget>.generate(question.options.length, (optIndex) {
          final isSelected = selectedOption == optIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SelectableOptionTile(
              index: optIndex,
              text: question.options[optIndex],
              state: isSelected ? OptionVisualState.selected : OptionVisualState.neutral,
              selectedBackgroundColor: AppColors.optionSelectedQuizBg,
              neutralBadgeColor: AppColors.optionBadgeBg,
              padding: 14,
              badgeSize: 30,
              badgeSpacing: 11,
              fontSize: 13,
              lineHeight: 1.35,
              onTap: () => onSelectOption(optIndex),
            ),
          );
        }),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isAnswered ? onNextOrSubmit : null,
            child: Text(isLast ? 'Kirim Jawaban' : 'Pertanyaan Berikutnya'),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Penilaian dan pembahasan lengkap akan dievaluasi oleh server setelah dikirim.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
