import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../../stats/providers/toeic_study_hub_provider.dart';
import '../../../stats/ui/widgets/toeic_study_hub_card.dart';

/// Compact TOEIC target roadmap strip displayed on [DecksScreen].
class ToeicStudyHubBanner extends ConsumerWidget {
  const ToeicStudyHubBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(toeicStudyHubProvider);
    return ToeicStudyHubBannerView(
      summary: summary,
      onOpenHub: () => context.go(AppRoutes.stats),
    );
  }
}

/// Stateless presentational view for [ToeicStudyHubBanner] (directly testable).
class ToeicStudyHubBannerView extends StatelessWidget {
  final ToeicStudyHubSummary summary;
  final VoidCallback onOpenHub;

  const ToeicStudyHubBannerView({
    super.key,
    required this.summary,
    required this.onOpenHub,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all12,
      child: Row(
        children: [
          FlankiStatusPill(
            label: 'TOEIC ${summary.band.score}+',
            tone: FlankiPillTone.brandSoft,
            borderRadius: AppRadius.borderFull,
            padding: AppEdgeInsets.h8v4,
            fontSize: AppTypography.sub,
          ),
          AppGaps.h8,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.studyHubOverallProgress(summary.overallPercent),
                  style: context.textStyles.xSmallSemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formatStudyHubActionLabel(l10n, summary.nextAction),
                  style: context.textStyles.xSmallMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppGaps.h8,
          OutlineButton(
            size: ButtonSize.small,
            onPressed: onOpenHub,
            child: Text(l10n.studyHubBannerCta),
          ),
        ],
      ),
    );
  }
}
