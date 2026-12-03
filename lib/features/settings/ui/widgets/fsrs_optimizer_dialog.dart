import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/fsrs/fsrs_optimizer_service.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../providers/settings_notifier.dart';
import 'fsrs_optimizer_progress_card.dart';
import 'fsrs_optimizer_result_view.dart';

class FsrsOptimizerDialog extends ConsumerStatefulWidget {
  final bool isDesktop;

  const FsrsOptimizerDialog({super.key, this.isDesktop = false});

  static Future<void> show(BuildContext context) {
    return AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: AppDimensions.modalDesktopMaxWidth,
      builder: (context, isDesktop) => FsrsOptimizerDialog(isDesktop: isDesktop),
    );
  }

  @override
  ConsumerState<FsrsOptimizerDialog> createState() =>
      _FsrsOptimizerDialogState();
}

class _FsrsOptimizerDialogState extends ConsumerState<FsrsOptimizerDialog> {
  bool _isOptimizing = false;
  FsrsOptimizationResult? _result;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    // Narrow reactive rebuild scope strictly to custom parameters existence
    final hasCustomWeights = ref.watch(
      studySettingsProvider.select((s) => s.fsrsCustomParameters != null),
    );
    final studySettingsNotifier = ref.read(studySettingsProvider.notifier);

    final logs = DatabaseService.instance.getAllReviewLogs();
    final totalReviews = logs.length;
    final canOptimize = FsrsOptimizerService.canOptimize(totalReviews);

    return AdaptiveModalFrame(
      isDesktop: widget.isDesktop,
      header: _buildHeader(theme, colors, l10n, hasCustomWeights),
      padding: EdgeInsets.fromLTRB(
        widget.isDesktop ? AppSpacing.xl : AppSpacing.md,
        AppSpacing.md,
        widget.isDesktop ? AppSpacing.xl : AppSpacing.md,
        widget.isDesktop ? AppSpacing.xl : AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isOptimizing)
            _buildLoadingState(theme, l10n)
          else if (_result != null)
            FsrsOptimizerResultView(
              result: _result!,
              logLossTitle: l10n.fsrsMetricsLogLoss,
              rmseTitle: l10n.fsrsMetricsRmse,
              defaultLabel: l10n.defaultLabel,
            )
          else
            _buildInitialView(theme, l10n, totalReviews, canOptimize),
          if (!_isOptimizing) ...[
            AppGaps.v20,
            _buildActionFooter(
              l10n,
              canOptimize,
              hasCustomWeights,
              studySettingsNotifier,
              logs,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    bool hasCustomWeights,
  ) {
    final horizontalPad = widget.isDesktop ? AppSpacing.xl : AppSpacing.md;
    final topPad = widget.isDesktop ? AppSpacing.lg : AppSpacing.xs;

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        topPad,
        horizontalPad,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.fsrsOptimizerTitle,
                  style: TextStyle(
                    fontSize: AppTypography.large,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.foreground,
                  ),
                ),
                FlankiStatusPill(
                  label: hasCustomWeights
                      ? l10n.fsrsWeightsCustomBadge
                      : l10n.fsrsWeightsDefaultBadge,
                  tone: hasCustomWeights
                      ? FlankiPillTone.brandSoft
                      : FlankiPillTone.neutral,
                ),
              ],
            ),
          ),
          AppGaps.h8,
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.touchTargetMin,
              minHeight: AppDimensions.touchTargetMin,
            ),
            child: IconButton.ghost(
              density: ButtonDensity.icon,
              icon: const Icon(LucideIcons.x, size: AppIconSize.md),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme, dynamic l10n) {
    return Center(
      child: Padding(
        padding: AppEdgeInsets.all32,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            AppGaps.v16,
            Text(
              l10n.fsrsOptimizerOptimizing,
              style: theme.typography.small.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialView(
    ThemeData theme,
    dynamic l10n,
    int totalReviews,
    bool canOptimize,
  ) {
    const minReviews = FsrsOptimizerService.minRequiredReviews;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.fsrsOptimizerSubtitle,
          style: theme.typography.small.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        AppGaps.v16,
        FsrsOptimizerProgressCard(
          totalReviews: totalReviews,
          minReviews: minReviews,
          canOptimize: canOptimize,
          readyMessage: l10n.fsrsOptimizerReady(totalReviews),
          notReadyMessage: l10n.fsrsOptimizerMinReviewsRequired(
            minReviews,
            totalReviews,
          ),
        ),
        if (_errorMessage != null) ...[
          AppGaps.v12,
          Text(
            _errorMessage!,
            style: theme.typography.small.copyWith(
              color: theme.colorScheme.destructive,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionFooter(
    AppLocalizations l10n,
    bool canOptimize,
    bool hasCustomWeights,
    StudySettingsNotifier notifier,
    dynamic logs,
  ) {
    Future<void> handleReset() async {
      await notifier.resetFsrsParameters();
      if (!mounted) return;
      _showToast(l10n.fsrsOptimizerResetToast, LucideIcons.rotateCcw);
      Navigator.of(context).pop();
    }

    final closeButton = Button.ghost(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(l10n.closeButton),
    );

    if (_result != null) {
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          closeButton,
          Button.outline(
            onPressed: handleReset,
            child: Text(l10n.fsrsOptimizerReset),
          ),
          Button.primary(
            onPressed: () async {
              await notifier.saveFsrsCustomParameters(
                _result!.optimizedParameters,
              );
              if (!mounted) return;
              _showToast(l10n.fsrsOptimizerSuccessToast, LucideIcons.check);
              Navigator.of(context).pop();
            },
            child: Text(l10n.fsrsOptimizerApply),
          ),
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        closeButton,
        if (hasCustomWeights)
          Button.outline(
            onPressed: handleReset,
            child: Text(l10n.fsrsOptimizerReset),
          ),
        Button.primary(
          onPressed: canOptimize ? () => _runOptimization(logs) : null,
          child: Text(l10n.fsrsOptimizerStart),
        ),
      ],
    );
  }

  void _showToast(String title, IconData icon) {
    showToast(
      context: context,
      builder: (context, overlay) => FlankiHairlineCard(
        padding: AppEdgeInsets.h16v12,
        child: Basic(title: Text(title), leading: Icon(icon)),
      ),
    );
  }

  Future<void> _runOptimization(dynamic logs) async {
    setState(() {
      _isOptimizing = true;
      _errorMessage = null;
    });
    try {
      final currentParams = ref
          .read(studySettingsProvider)
          .fsrsCustomParameters;
      final res = await FsrsOptimizerService.optimizeAsync(
        logs,
        currentWeights: currentParams,
      );
      if (mounted) {
        setState(() {
          _isOptimizing = false;
          _result = res;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOptimizing = false;
          _errorMessage = e.toString();
        });
      }
    }
  }
}
