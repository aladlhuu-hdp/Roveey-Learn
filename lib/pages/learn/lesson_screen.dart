import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_error_mapper.dart';
import '../../models/learning_module.dart';
import '../../models/quiz_question.dart';
import '../../repositories/learning_repository.dart';
import '../../widgets/auth/auth_gate.dart';
import '../quiz/quiz_screen.dart';
import 'widgets/lesson_header_section.dart';
import 'widgets/lesson_materials_section.dart';
import 'widgets/lesson_module_quiz_section.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.module,
    required this.alreadyCompleted,
    required this.onComplete,
  });

  final LearningModule module;
  final bool alreadyCompleted;
  final Future<void> Function() onComplete;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isLoadingMaterials = true;
  List<LearningMaterial> _materials = <LearningMaterial>[];
  String? _materialContent;
  String? _materialTakeaway;
  List<QuizQuestion> _moduleQuestions = <QuizQuestion>[];
  int? _selectedAnswer;
  bool _isSubmitting = false;
  QuizSubmitResult? _quizResult;
  late bool _hasPassedModuleQuiz = widget.alreadyCompleted;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    final repo = context.read<LearningRepository>();
    try {
      final materials = await repo.getMaterialsForModule(widget.module.id);
      _materials = materials;
      if (materials.isNotEmpty) {
        _materialContent = materials.first.content;
        _materialTakeaway = materials.first.takeaway ?? widget.module.takeaway;
      }
    } catch (e) {
      debugPrint('LessonScreen: fallback materi modul ${widget.module.id}: $e');
    }

    try {
      final questions = await repo.getQuizQuestions(
        quizType: 'module',
        moduleId: widget.module.id,
      );
      _moduleQuestions = questions;
    } catch (e) {
      debugPrint('LessonScreen: gagal memuat kuis modul ${widget.module.id}: $e');
    }

    if (mounted) {
      setState(() => _isLoadingMaterials = false);
    }
  }

  void _openModuleQuiz() {
    final controller = context.read<AppController>();
    RequireLogin.ensureAuthenticated(
      context,
      isAuthenticated: controller.isAuthenticated,
      featureName: 'Kuis modul',
      onActivateProfile: controller.activateProfile,
      onReady: () {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuizScreen(
              quizType: 'module',
              moduleId: widget.module.id,
              onComplete: (score) {
                setState(() {
                  if (score >= AppConstants.quizPassingScore) {
                    _hasPassedModuleQuiz = true;
                  }
                });
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleComplete() async {
    final controller = context.read<AppController>();
    if (!controller.isAuthenticated) {
      RequireLogin.ensureAuthenticated(
        context,
        isAuthenticated: false,
        featureName: 'Menandai modul selesai',
        onActivateProfile: controller.activateProfile,
        onReady: () {
          if (mounted) _handleComplete();
        },
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await widget.onComplete();
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final errorMsg = AppErrorMapper.toUserMessage(e);
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Gagal Menyelesaikan Modul'),
            content: Text(errorMsg),
            actions: <Widget>[
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Mengerti'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _submitModuleQuiz() async {
    if (_moduleQuestions.isEmpty || _selectedAnswer == null) return;
    final controller = context.read<AppController>();
    if (!controller.isAuthenticated) {
      RequireLogin.ensureAuthenticated(
        context,
        isAuthenticated: false,
        featureName: 'Kuis modul',
        onActivateProfile: controller.activateProfile,
        onReady: () {
          if (mounted) _submitModuleQuiz();
        },
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final question = _moduleQuestions.first;
      final submission = QuizAnswerSubmission(
        questionId: question.id,
        selectedOption: _selectedAnswer!,
      );
      final result = await controller.submitQuiz(
        quizType: 'module',
        moduleId: widget.module.id,
        answers: <Map<String, dynamic>>[submission.toJson()],
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _quizResult = result;
          if (result.isPassed) {
            _hasPassedModuleQuiz = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final msg = AppErrorMapper.toUserMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final moduleBadgeLabel = 'Modul ${module.orderIndex.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modul belajar', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: <Widget>[
          Container(
            margin: const EdgeInsets.only(right: 18),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.moduleBadgeBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              moduleBadgeLabel,
              style: const TextStyle(
                color: AppColors.forest,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
      body: _isLoadingMaterials
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(color: AppColors.forest),
                  SizedBox(height: 16),
                  Text('Memuat materi modul...'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: <Widget>[
                LessonHeaderSection(module: module),
                const SizedBox(height: 20),
                LessonMaterialsSection(
                  materials: _materials,
                  fallbackContent: _materialContent ?? module.description,
                  fallbackTakeaway: _materialTakeaway ?? module.takeaway,
                ),
                if (_moduleQuestions.isNotEmpty)
                  LessonModuleQuizSection(
                    sectionNumber: (_materials.isEmpty ? 1 : _materials.length) + 1,
                    questions: _moduleQuestions,
                    hasPassedModuleQuiz: _hasPassedModuleQuiz,
                    selectedAnswer: _selectedAnswer,
                    quizResult: _quizResult,
                    isSubmitting: _isSubmitting,
                    onOpenMultiQuestionQuiz: _openModuleQuiz,
                    onSelectInlineAnswer: (index) => setState(() => _selectedAnswer = index),
                    onSubmitInlineQuiz: _submitModuleQuiz,
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _handleComplete,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.alreadyCompleted
                                ? 'Kembali ke Jalur Belajar'
                                : 'Selesaikan Modul',
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
