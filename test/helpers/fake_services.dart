import 'dart:async';
import 'package:rooveylearn/main.dart';

/// Test double for [AuthService] that works without a Supabase backend.
///
/// Optional error hooks ([registerError], [signInError], [updateNameError])
/// allow tests to exercise failure handling paths.
class FakeAuthService implements AuthService {
  UserProfile? _currentUser;
  final StreamController<UserProfile?> _authStream =
      StreamController<UserProfile?>.broadcast();

  final Object? registerError;
  final Object? signInError;
  final Object? updateNameError;

  int registerCalls = 0;
  int signInCalls = 0;
  int signOutCalls = 0;

  FakeAuthService({
    UserProfile? initialUser,
    this.registerError,
    this.signInError,
    this.updateNameError,
  }) : _currentUser = initialUser;

  @override
  Future<UserProfile?> currentProfile() async => _currentUser;

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    registerCalls++;
    if (registerError != null) throw registerError!;
    final user = UserProfile(
      id: 'fake-user-123',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      createdAt: DateTime.now().toIso8601String(),
    );
    _currentUser = user;
    _authStream.add(user);
    return user;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (signInError != null) throw signInError!;
    final user = UserProfile(
      id: 'fake-user-123',
      name: email.split('@').first,
      email: email.trim().toLowerCase(),
      createdAt: DateTime.now().toIso8601String(),
    );
    _currentUser = user;
    _authStream.add(user);
    return user;
  }

  @override
  Future<UserProfile> updateName(UserProfile profile, String name) async {
    if (updateNameError != null) throw updateNameError!;
    final updated = profile.copyWith(name: name.trim());
    _currentUser = updated;
    _authStream.add(updated);
    return updated;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _currentUser = null;
    _authStream.add(null);
  }

  @override
  Stream<UserProfile?> authStateChanges() => _authStream.stream;
}

typedef QuizSubmitOverride = QuizSubmitResult Function(
  String quizType,
  int? moduleId,
  List<Map<String, dynamic>> answers,
);

/// In-memory [ProgressService] with configurable success, failure, and
/// sequential-prerequisite behaviour for controller and widget tests.
class FakeProgressService implements ProgressService {
  Set<int> completedModules;
  int? quizScore;
  int? preTestScore;
  CertificateData? certificate;
  bool welcomeCompleted;
  final List<Map<String, dynamic>> recordedSimulations =
      <Map<String, dynamic>>[];

  final Object? loadProgressError;
  final Object? completeModuleError;
  final Object? submitQuizError;
  final Object? issueCertificateError;
  final QuizSubmitOverride? submitQuizOverride;

  int completeModuleCalls = 0;
  int submitQuizCalls = 0;
  int issueCertificateCalls = 0;

  FakeProgressService({
    Set<int>? completedModules,
    this.quizScore,
    this.preTestScore,
    this.certificate,
    this.welcomeCompleted = false,
    Set<String>? exploredTopics,
    this.loadProgressError,
    this.completeModuleError,
    this.submitQuizError,
    this.issueCertificateError,
    this.submitQuizOverride,
  })  : completedModules = completedModules ?? <int>{},
        _exploredTopics = exploredTopics ?? <String>{};

  final Set<String> _exploredTopics;

  @override
  Future<ProgressData> loadProgress(UserProfile? profile) async {
    if (loadProgressError != null) throw loadProgressError!;
    if (profile == null) return ProgressData.empty();
    return ProgressData(
      completedModules: completedModules,
      quizScore: quizScore,
      preTestScore: preTestScore,
      certificate: certificate,
    );
  }

  @override
  Future<Map<String, dynamic>> completeModule(int moduleId) async {
    completeModuleCalls++;
    if (completeModuleError != null) throw completeModuleError!;
    if (moduleId > 1 && !completedModules.contains(moduleId - 1)) {
      throw Exception(
        'Alur belajar bertahap: Anda harus menyelesaikan modul sebelumnya '
        '(Modul ${moduleId - 1}) terlebih dahulu.',
      );
    }
    completedModules.add(moduleId);
    return <String, dynamic>{
      'success': true,
      'message': 'Modul $moduleId berhasil diselesaikan.',
    };
  }

  @override
  Future<QuizSubmitResult> submitQuiz({
    required String quizType,
    int? moduleId,
    required List<Map<String, dynamic>> answers,
  }) async {
    submitQuizCalls++;
    if (submitQuizError != null) throw submitQuizError!;
    if (submitQuizOverride != null) {
      return submitQuizOverride!(quizType, moduleId, answers);
    }

    final total = answers.isEmpty ? 5 : answers.length;
    final correct = answers.length; // Fake default: all answers considered correct
    final score = (correct / total * 100).round();
    final isPassed = score >= 80;

    final evaluations = answers.map((ans) {
      return QuizEvaluation(
        questionId: ans['question_id']?.toString() ?? '',
        selectedOption: ans['selected_option'] as int?,
        correctOptionIndex: ans['selected_option'] as int? ?? 0,
        isCorrect: true,
        explanation: 'Penjelasan server: jawaban tepat.',
      );
    }).toList();

    return QuizSubmitResult(
      assessmentId: 'fake-assessment-id-123',
      quizType: quizType,
      moduleId: moduleId,
      score: score,
      totalQuestions: total,
      correctAnswers: correct,
      isPassed: isPassed,
      attemptNumber: 1,
      evaluations: evaluations,
    );
  }

  @override
  Future<CertificateData?> getCertificate(UserProfile profile) async =>
      certificate;

  @override
  Future<CertificateData> issueCertificate() async {
    issueCertificateCalls++;
    if (issueCertificateError != null) throw issueCertificateError!;
    final cert = CertificateData(
      certificateId: 'fake-cert-uuid',
      certificateNumber: 'ROOVEY-20261018-ABC123',
      participantName: 'Peserta Uji',
      finalScore: quizScore ?? 100,
      issuedAt: DateTime.now().toIso8601String(),
    );
    certificate = cert;
    return cert;
  }

  @override
  Future<void> recordSimulationAttempt({
    required String simulationType,
    int? moduleId,
    required bool isSuccess,
    int score = 100,
    String? feedback,
    Map<String, dynamic>? payload,
  }) async {
    recordedSimulations.add(<String, dynamic>{
      'simulation_type': simulationType,
      'module_id': moduleId,
      'is_success': isSuccess,
      'score': score,
      'feedback': feedback,
      'payload': payload,
    });
  }

  @override
  Future<bool> hasCompletedWelcome() async => welcomeCompleted;

  @override
  Future<void> setCompletedWelcome(bool completed) async {
    welcomeCompleted = completed;
  }

  @override
  Future<Set<String>> getExploredTopics() async => _exploredTopics;

  @override
  Future<void> saveExploredTopic(String topicId) async {
    _exploredTopics.add(topicId);
  }
}

/// In-memory [LearningRepository] with optional failure injection for
/// exercising repository fallback/error handling.
class FakeLearningRepository implements LearningRepository {
  final List<LearningModule> modules;
  final List<QuizQuestion> questions;
  final Object? getModulesError;
  final Object? getMaterialsError;
  final Object? getQuizQuestionsError;

  FakeLearningRepository({
    List<LearningModule>? modules,
    List<QuizQuestion>? questions,
    this.getModulesError,
    this.getMaterialsError,
    this.getQuizQuestionsError,
  })  : modules = modules ?? defaultLearningModules,
        questions = questions ??
            const <QuizQuestion>[
              QuizQuestion(
                id: '44444444-4444-4444-4444-444444444401',
                quizType: 'pretest',
                questionText: 'Di mana mangrove umumnya tumbuh?',
                options: <String>[
                  'Di puncak pegunungan',
                  'Di wilayah pesisir yang dipengaruhi pasang surut',
                  'Di gurun pasir',
                  'Di danau air tawar dataran tinggi',
                ],
                orderIndex: 1,
              ),
              QuizQuestion(
                id: '55555555-5555-5555-5555-555555555511',
                quizType: 'module',
                moduleId: 1,
                questionText:
                    'Ciri utama lingkungan tempat hidup mangrove adalah...',
                options: <String>[
                  'Tergenang air tawar sepanjang tahun',
                  'Dipengaruhi pasang surut air laut dan bersubstrat lumpur',
                  'Tanah kering berbatu',
                  'Bersalju pada musim dingin',
                ],
                orderIndex: 1,
              ),
              QuizQuestion(
                id: '22222222-2222-2222-2222-222222222201',
                quizType: 'final',
                questionText:
                    'Apa yang membuat mangrove penting bagi ekosistem pesisir?',
                options: <String>[
                  'Hanya memperindah pemandangan',
                  'Menyediakan habitat dan membantu menstabilkan sedimen',
                  'Menghilangkan seluruh gelombang laut',
                  'Mengubah air laut menjadi air tawar',
                ],
                orderIndex: 1,
              ),
              QuizQuestion(
                id: '22222222-2222-2222-2222-222222222202',
                quizType: 'final',
                questionText:
                    'Apa yang sebaiknya diperiksa sebelum rehabilitasi?',
                options: <String>[
                  'Warna seragam relawan',
                  'Jumlah bibit sebanyak-banyaknya',
                  'Kesesuaian lokasi dan kondisi hidrologi',
                  'Desain spanduk kegiatan',
                ],
                orderIndex: 2,
              ),
            ];

  @override
  Future<List<LearningModule>> getModules() async {
    if (getModulesError != null) throw getModulesError!;
    return modules;
  }

  @override
  Future<List<LearningMaterial>> getMaterialsForModule(int moduleId) async {
    if (getMaterialsError != null) throw getMaterialsError!;
    return <LearningMaterial>[
      LearningMaterial(
        id: 'mat-$moduleId',
        moduleId: moduleId,
        title: 'Materi Modul $moduleId',
        content: 'Isi materi pengenalan ekosistem mangrove dan fungsinya.',
        takeaway: 'Inti pembelajaran modul $moduleId.',
        orderIndex: 1,
      ),
    ];
  }

  @override
  Future<List<QuizQuestion>> getQuizQuestions({
    required String quizType,
    int? moduleId,
  }) async {
    if (getQuizQuestionsError != null) throw getQuizQuestionsError!;
    return questions
        .where((q) =>
            q.quizType == quizType && (moduleId == null || q.moduleId == moduleId))
        .toList();
  }

  @override
  List<ExplorerTopic> getExplorerTopics() => explorerTopics;

  @override
  List<ProtocolStep> getPlantingSteps() => correctPlantingSteps;

  @override
  Future<Map<String, dynamic>> verifyCertificate(String certificateNumber) async {
    return <String, dynamic>{
      'valid': true,
      'certificate_number': certificateNumber,
      'participant_name': 'Peserta Uji',
      'program_name': 'Dasar Pengelolaan Mangrove',
      'issued_at': DateTime.now().toIso8601String(),
      'status': 'active',
    };
  }
}
