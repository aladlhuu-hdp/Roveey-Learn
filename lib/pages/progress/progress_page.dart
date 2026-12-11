import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/explorer_topic.dart';
import '../../models/learning_module.dart';
import '../../models/user_profile.dart';
import '../../repositories/learning_repository.dart';
import '../../widgets/auth/auth_gate.dart';
import '../../widgets/common/eyebrow.dart';
import '../../widgets/common/note_card.dart';
import '../../widgets/common/section_heading.dart';
import 'widgets/achievements_grid.dart';
import 'widgets/progress_cards.dart';
import 'widgets/progress_overview_card.dart';

export 'widgets/progress_cards.dart'
    show LearningImprovementCard, BadgeCard, CertificateCard, certificateDate;

class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.completedModules,
    this.totalModules = 5,
    required this.exploredCount,
    required this.quizScore,
    required this.preTestScore,
    required this.profile,
    required this.certificateId,
    required this.certificateIssuedAt,
    this.onLogin,
    this.onClaimCertificate,
  });

  final Set<int> completedModules;
  final int totalModules;
  final int exploredCount;
  final int? quizScore;
  final int? preTestScore;
  final UserProfile? profile;
  final String? certificateId;
  final String? certificateIssuedAt;
  final VoidCallback? onLogin;
  final VoidCallback? onClaimCertificate;

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: <Widget>[
          const Eyebrow(label: 'PERJALANAN BELAJARMU'),
          const SizedBox(height: 9),
          Text(
            'Lihat sejauh\nmana kamu tumbuh.',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 25),
          AuthGatePromptCard(
            featureName: 'Halaman Progres',
            onLoginSuccess: (_) async {
              if (onLogin != null) onLogin!();
            },
          ),
        ],
      );
    }

    final totalTopics =
        context.read<LearningRepository?>()?.getExplorerTopics().length ?? explorerTopics.length;
    final effectiveTotal = totalModules > 0 ? totalModules : defaultLearningModules.length;
    final progress = (completedModules.length / effectiveTotal).clamp(0.0, 1.0);
    final passedFinalQuiz = (quizScore ?? 0) >= AppConstants.quizPassingScore;
    final certificateUnlocked = completedModules.length >= effectiveTotal &&
        passedFinalQuiz &&
        certificateIssuedAt != null &&
        certificateId != null;

    final canClaimCertificate =
        completedModules.length >= effectiveTotal && passedFinalQuiz && certificateId == null;

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          sliver: SliverList.list(
            children: <Widget>[
              const Eyebrow(label: 'PERJALANAN BELAJARMU'),
              const SizedBox(height: 9),
              Text(
                'Lihat sejauh\nmana kamu tumbuh.',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 19),
              ProgressOverviewCard(
                progress: progress,
                completedCount: completedModules.length,
                totalModules: totalModules,
                exploredCount: exploredCount,
                totalTopics: totalTopics,
              ),
              if (preTestScore != null && quizScore != null) ...<Widget>[
                const SizedBox(height: 12),
                LearningImprovementCard(
                  preTestScore: preTestScore!,
                  postTestScore: quizScore!,
                ),
              ],
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'Pencapaianmu',
                subtitle: 'Terbuka berdasarkan aktivitas yang sudah kamu selesaikan.',
              ),
              const SizedBox(height: 12),
              AchievementsGrid(
                exploredCount: exploredCount,
                quizScore: quizScore,
                completedCount: completedModules.length,
                totalModules: totalModules,
              ),
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'Sertifikat penyelesaian',
                subtitle:
                    'Selesaikan kelima modul, raih nilai minimal 80%, dan masuk ke akun.',
              ),
              const SizedBox(height: 12),
              CertificateCard(
                unlocked: certificateUnlocked,
                hasProfile: true,
                participantName: profile?.name ?? '',
                quizScore: quizScore,
                certificateId: certificateId,
                issuedAt: certificateIssuedAt,
              ),
              if (canClaimCertificate && onClaimCertificate != null) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onClaimCertificate,
                    icon: const Icon(Icons.workspace_premium_rounded),
                    label: const Text('Terbitkan Sertifikat Sekarang'),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const NoteCard(
                text:
                    'Progres belajar tersimpan aman di akun RooveyLearn. Nilai dan sertifikat diverifikasi resmi oleh server.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
