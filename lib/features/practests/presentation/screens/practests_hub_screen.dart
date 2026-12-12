import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/practests/data/practest_seed.dart';
import 'package:smartbulls/features/practests/domain/entities/practest_entities.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/segmented_toggle.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

class PractestsHubScreen extends StatefulWidget {
  const PractestsHubScreen({this.embedded = false, super.key});

  final bool embedded;

  @override
  State<PractestsHubScreen> createState() => _PractestsHubScreenState();
}

class _PractestsHubScreenState extends State<PractestsHubScreen> {
  PracTestSegment _segment = PracTestSegment.fno;
  PracTestListMode _mode = PracTestListMode.upcoming;

  List<PracTestContest> get _visible {
    final source = _mode == PracTestListMode.upcoming
        ? PracTestSeed.upcomingContests
        : PracTestSeed.myContests;
    return source.where((c) => c.segment == _segment).toList();
  }

  void _openContest(String id) {
    context.pushNamed(
      RouteNames.contest,
      pathParameters: {'id': id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: widget.embedded
              ? const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                )
              : AppSpacing.screenPadding.copyWith(bottom: 0),
          child: SegmentedToggle<PracTestSegment>(
            options: [
              SegmentOption(
                value: PracTestSegment.fno,
                label: AppStrings.fno,
                color: colors.segmentFno,
              ),
              SegmentOption(
                value: PracTestSegment.equity,
                label: AppStrings.equity,
                color: colors.segmentEquity,
              ),
              SegmentOption(
                value: PracTestSegment.crypto,
                label: AppStrings.crypto,
                color: colors.segmentCrypto,
              ),
            ],
            selected: _segment,
            onChanged: (v) => setState(() => _segment = v),
          ).animatedEntrance(context),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: AppSpacing.page,
          child: SegmentedToggle<PracTestListMode>(
            dense: true,
            options: const [
              SegmentOption(
                value: PracTestListMode.upcoming,
                label: AppStrings.upcoming,
              ),
              SegmentOption(
                value: PracTestListMode.mine,
                label: AppStrings.myPracTest,
              ),
            ],
            selected: _mode,
            onChanged: (v) => setState(() => _mode = v),
          ),
        ),
        Expanded(
          child: _ContestList(contests: _visible, onJoin: _openContest),
        ),
        Padding(
          padding: AppSpacing.page,
          child: OutlinedButton(
            onPressed: () {},
            child: const Text(AppStrings.viewPast),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );

    if (widget.embedded) {
      return body;
    }

    return SbScaffold(
      showBack: true,
      title: AppStrings.pracTests,
      body: ColoredBox(color: colors.groupedBackground, child: body),
    );
  }
}

class _ContestList extends StatelessWidget {
  const _ContestList({
    required this.contests,
    required this.onJoin,
  });

  final List<PracTestContest> contests;
  final void Function(String id) onJoin;

  @override
  Widget build(BuildContext context) {
    if (contests.isEmpty) {
      return StateView.empty(
        title: AppStrings.noPracTests,
        actionLabel: AppStrings.joinNow,
        onAction: () {},
      );
    }

    return ListView.separated(
      padding: AppSpacing.screenPadding.copyWith(top: 0),
      itemCount: contests.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final contest = contests[index];
        return _ContestCard(
          contest: contest,
          index: index,
          onJoin: () => onJoin(contest.id),
        );
      },
    );
  }
}

class _ContestCard extends StatelessWidget {
  const _ContestCard({
    required this.contest,
    required this.index,
    required this.onJoin,
  });

  final PracTestContest contest;
  final int index;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon.hero(AppIcons.trophy, color: colors.pending),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  contest.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            contest.startsAtLabel,
            style: text.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            contest.prizePoolLabel,
            style: text.labelLarge?.copyWith(
              color: colors.brandPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: AppStrings.joinNow,
            onPressed: onJoin,
            tone: ButtonTone.brand,
          ),
        ],
      ),
    ).animatedEntrance(context, delayMs: AppMotion.stagger(index));
  }
}
