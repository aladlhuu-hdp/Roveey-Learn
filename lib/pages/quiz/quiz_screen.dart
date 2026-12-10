import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_error_mapper.dart';
import '../../models/quiz_question.dart';
import '../../repositories/learning_repository.dart';
import 'quiz_result_screen.dart';
import 'widgets/quiz_question_content.dart';
import 'widgets/quiz_status_views.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.onComplete,
    this.isPreTest = false,
    this.moduleId,
    this.quizType,
  });

  final ValueChanged<int> onComplete;
  final bool isPreTest;
  final int? moduleId;
  final String? quizType;

  String get effectiveQuizType =>
      quizType ?? (isPreTest ? 'pretest' : (moduleId != null ? 'module' : 'final'));

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<QuizQuestion> _questions = <QuizQuestion>[];
  bool _isLoading = true;
  String? _loadError;
  int _currentIndex = 0;
  final Map<String, int> _selectedAnswers = <String, int>{};
  bool _isSubmitting = false;
  QuizSubmitResult? _submitResult;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final repository = context.read<LearningRepository>();
      final questions = await repository.getQuizQuestions(
        quizType: widget.effectiveQuizType,
        moduleId: widget.moduleId,
      );

      if (mounted) {
        setState(() {
          _questions = questions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = AppErrorMapper.toUserMessage(e);
          _isLoading = false;
        });
      }
    }
  }

  void _selectAnswer(String questionId, int optionIndex) {
    setState(() {
      _selectedAnswers[questionId] = optionIndex;
    });
  }

  Future<void> _submitAllAnswers() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    final answersPayload = _questions
        .map(
          (q) => QuizAnswerSubmission(
            questionId: q.id,
            selectedOption: _selectedAnswers[q.id] ?? 0,
          ).toJson(),
        )
        .toList();

    try {
      final controller = context.read<AppController>();
      final result = await controller.submitQuiz(
        quizType: widget.effectiveQuizType,
        moduleId: widget.moduleId,
        answers: answersPayload,
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitResult = result;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final errorMessage = AppErrorMapper.toUserMessage(e);
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Gagal Mengirim Jawaban'),
            content: Text(errorMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _submitAllAnswers();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _nextOrSubmit() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex += 1;
      });
    } else {
      _submitAllAnswers();
    }
  }

  String get _appBarTitle {
    switch (widget.effectiveQuizType) {
      case 'pretest':
        return 'Pre-test mangrove';
      case 'module':
        final moduleNum =
            widget.moduleId != null ? widget.moduleId!.toString().padLeft(2, '0') : '';
        return 'Kuis modul $moduleNum';
      case 'final':
      default:
        return 'Asesmen akhir mangrove';
    }
  }

  String get _eyebrowLabel {
    switch (widget.effectiveQuizType) {
      case 'pretest':
        return 'TES AWAL';
      case 'module':
        return 'KUIS MODUL';
      case 'final':
      default:
        return 'PENILAIAN AKHIR';
    }
  }

  String get _headlineText {
    switch (widget.effectiveQuizType) {
      case 'pretest':
        return 'Catat pemahaman awal.';
      case 'module':
        return 'Uji pemahaman modul.';
      case 'final':
      default:
        return 'Uji pemahamanmu.';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitResult != null) {
      return QuizResultScreen(
        result: _submitResult!,
        isPreTest: widget.isPreTest,
        questions: _questions,
        onComplete: () {
          widget.onComplete(_submitResult!.score);
          Navigator.of(context).pop();
        },
      );
    }

    if (_isLoading) {
      return QuizLoadingView(appBarTitle: _appBarTitle);
    }

    if (_loadError != null) {
      return QuizErrorView(
        appBarTitle: _appBarTitle,
        errorMessage: _loadError!,
        onRetry: _fetchQuestions,
      );
    }

    if (_questions.isEmpty) {
      return QuizEmptyView(
        appBarTitle: _appBarTitle,
        isPreTest: widget.effectiveQuizType == 'pretest',
        onBack: () => Navigator.of(context).pop(),
      );
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _appBarTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                '${_currentIndex + 1} dari ${_questions.length}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isSubmitting
          ? const QuizSubmittingBody()
          : QuizQuestionContent(
              eyebrowLabel: _eyebrowLabel,
              headlineText: _headlineText,
              question: question,
              currentIndex: _currentIndex,
              totalQuestions: _questions.length,
              selectedOption: _selectedAnswers[question.id],
              onSelectOption: (optIndex) => _selectAnswer(question.id, optIndex),
              onNextOrSubmit: _nextOrSubmit,
            ),
    );
  }
}
