import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import '../core/config/supabase_config.dart';
import '../core/constants/app_constants.dart';
import '../widgets/auth/auth_gate.dart';
import 'auth/account_profile_screen.dart';
import 'auth/login_screen.dart';
import 'auth/welcome_screen.dart';
import 'explore/explore_page.dart';
import 'home/home_page.dart';
import 'learn/learn_page.dart';
import 'learn/lesson_screen.dart';
import 'learn/module_completion_screen.dart';
import 'progress/progress_page.dart';
import 'quiz/quiz_screen.dart';
import 'simulation/planting_sequence_screen.dart';
import 'simulation/refractometer_calibration_screen.dart';
import 'simulation/sequence_diagnostic_screen.dart';
import 'simulation/simulation_screen.dart';
import 'widgets/app_shell_views.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _fieldProtocolModuleId = 3;

  void _recordSimulationSafely(
    AppController controller, {
    required String simulationType,
    int? moduleId,
    required bool isSuccess,
  }) {
    unawaited(
      controller
          .recordSimulation(
            simulationType: simulationType,
            moduleId: moduleId,
            isSuccess: isSuccess,
          )
          .catchError((Object e) {
        debugPrint('AppShell: gagal mencatat simulasi $simulationType: $e');
      }),
    );
  }

  void _openAccount(AppController controller) {
    final profile = controller.profile;
    final Widget screen = profile == null
        ? LoginScreen(onAuthenticated: controller.activateProfile)
        : AccountProfileScreen(
            profile: profile,
            onNameChanged: controller.updateProfileName,
            onSignOut: controller.signOut,
          );
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openRegister(AppController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterScreen(onAuthenticated: controller.activateProfile),
      ),
    );
  }

  void _openLesson(AppController controller, int index) {
    if (!controller.isModuleUnlocked(index)) return;
    final modules = controller.modules;
    if (index >= modules.length) return;
    final module = modules[index];
    final wasCompleted = controller.isModuleCompleted(module.id);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(
          module: module,
          alreadyCompleted: wasCompleted,
          onComplete: () async {
            await controller.completeModule(module.id);
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => ModuleCompletionScreen(
                    module: module,
                    completedCount: controller.completedModules.length,
                    totalModules: controller.totalModules,
                    nextModuleTitle: index + 1 < controller.totalModules
                        ? controller.modules[index + 1].title
                        : null,
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void _openSimulation(AppController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SimulationScreen(
          onComplete: (correct) => _recordSimulationSafely(
            controller,
            simulationType: 'decision_making',
            isSuccess: correct,
          ),
        ),
      ),
    );
  }

  void _openPreTest(AppController controller) {
    RequireLogin.ensureAuthenticated(
      context,
      isAuthenticated: controller.isAuthenticated,
      featureName: 'Pre-test',
      onActivateProfile: controller.activateProfile,
      onReady: () {
        if (!mounted || controller.preTestScore != null) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuizScreen(
              isPreTest: true,
              onComplete: (_) {},
            ),
          ),
        );
      },
    );
  }

  void _openQuiz(AppController controller) {
    RequireLogin.ensureAuthenticated(
      context,
      isAuthenticated: controller.isAuthenticated,
      featureName: 'Asesmen Akhir',
      onActivateProfile: controller.activateProfile,
      onReady: () {
        if (!mounted) return;
        if (!controller.canTakeFinalQuiz) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Selesaikan seluruh 5 modul sebelum mengikuti Asesmen Akhir.'),
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuizScreen(
              quizType: 'final',
              onComplete: (_) {},
            ),
          ),
        );
      },
    );
  }

  void _openSequenceActivity(AppController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantingSequenceScreen(
          onComplete: (correct) => _recordSimulationSafely(
            controller,
            simulationType: 'planting_sequence',
            moduleId: _fieldProtocolModuleId,
            isSuccess: correct,
          ),
        ),
      ),
    );
  }

  void _openSequenceDiagnostic(AppController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SequenceDiagnosticScreen(
          onComplete: (correct) => _recordSimulationSafely(
            controller,
            simulationType: 'sequence_diagnostic',
            moduleId: _fieldProtocolModuleId,
            isSuccess: correct,
          ),
        ),
      ),
    );
  }

  void _openRefractometerActivity(AppController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RefractometerCalibrationScreen(
          onComplete: (correct) => _recordSimulationSafely(
            controller,
            simulationType: 'refractometer_calibration',
            moduleId: _fieldProtocolModuleId,
            isSuccess: correct,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTabPages(AppController controller) {
    return <Widget>[
      HomePage(
        completedCount: controller.completedModules.length,
        totalModules: controller.totalModules,
        profileName: controller.profile?.name,
        preTestScore: controller.preTestScore,
        onPreTest: () => _openPreTest(controller),
        canTakeFinalQuiz: controller.canTakeFinalQuiz,
        onAccount: () => _openAccount(controller),
        onExplore: () => controller.goToTab(1),
        onLearn: () => controller.goToTab(2),
        onQuiz: () => _openQuiz(controller),
        onSimulation: () => _openSimulation(controller),
      ),
      ExplorePage(
        exploredTopics: controller.exploredTopics,
        onTopicExplored: controller.exploreTopic,
      ),
      LearnPage(
        completedModules: controller.completedModules,
        preTestScore: controller.preTestScore,
        canTakeFinalQuiz: controller.canTakeFinalQuiz,
        isGuest: !controller.isAuthenticated,
        isModuleUnlocked: controller.isModuleUnlocked,
        modules: controller.modules,
        onOpenPreTest: () => _openPreTest(controller),
        onOpenModule: (index) => _openLesson(controller, index),
        onOpenQuiz: () => _openQuiz(controller),
        onOpenSimulation: () => _openSimulation(controller),
        onOpenSequence: () => _openSequenceActivity(controller),
        onOpenSequenceDiagnostic: () => _openSequenceDiagnostic(controller),
        onOpenRefractometer: () => _openRefractometerActivity(controller),
      ),
      ProgressPage(
        completedModules: controller.completedModules,
        totalModules: controller.totalModules,
        exploredCount: controller.exploredTopics.length,
        quizScore: controller.quizScore,
        preTestScore: controller.preTestScore,
        profile: controller.profile,
        certificateId: controller.certificateId,
        certificateIssuedAt: controller.certificateIssuedAt,
        onLogin: () => _openAccount(controller),
        onClaimCertificate: () => controller.tryIssueCertificate(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    if (controller.isLoading) {
      return const AppShellLoadingView();
    }

    if (controller.errorMessage != null &&
        !controller.hasCompletedWelcome &&
        controller.profile == null) {
      return AppShellInitErrorView(
        isConfigError: !SupabaseConfig.isConfigured,
        rawErrorMessage: controller.errorMessage!,
        onRetry: controller.init,
        onContinueAsGuest: controller.continueAsGuest,
      );
    }

    if (!controller.hasCompletedWelcome && controller.profile == null) {
      return WelcomeScreen(
        onRegister: () => _openRegister(controller),
        onSignIn: () => _openAccount(controller),
        onContinueAsGuest: controller.continueAsGuest,
      );
    }

    final pages = _buildTabPages(controller);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
            child: IndexedStack(
              index: controller.tab,
              children: List<Widget>.generate(
                pages.length,
                (index) => TickerMode(
                  enabled: controller.tab == index,
                  child: pages[index],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppShellBottomNavBar(
        selectedIndex: controller.tab,
        onDestinationSelected: controller.goToTab,
      ),
    );
  }
}
