import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';
import 'package:smartbulls/features/home/presentation/widgets/hero_portfolio_card.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/market_segment_ui.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/portfolio/portfolio_analytics.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolioRepo = context.read<PortfolioRepository>();
    final market = context.watch<MarketBloc>().state;

    return StreamBuilder(
      stream: portfolioRepo.stream,
      initialData: portfolioRepo.current,
      builder: (context, snapshot) {
        final portfolio = snapshot.data!;
        final quoteFor = market is MarketLive ? market.quoteFor : (_) => null;
        final invested = PortfolioAnalytics.invested(portfolio);
        final unrealized = PortfolioAnalytics.unrealized(portfolio, quoteFor);
        final netPnl = PortfolioAnalytics.netPnl(portfolio, quoteFor);
        final roiBps = PortfolioAnalytics.roi(portfolio, quoteFor);
        final roiFraction = PortfolioAnalytics.roiProgress(roiBps);

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.bottomCtaPadding,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  BlocBuilder<SessionCubit, SessionState>(
                    builder: (context, session) {
                      if (session.status != AuthStatus.guest) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: SurfaceCard(
                          tone: SurfaceTone.muted,
                          padding: AppSpacing.cardCompact,
                          child: Row(
                            children: [
                              AppIcon.list(
                                AppIcons.info,
                                color: context.colors.brandPrimaryDark,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  AppStrings.guestBanner,
                                  style: context.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ).animatedEntrance(context, delayMs: 0),
                      );
                    },
                  ),
                  HeroPortfolioCard(
                    balance: portfolio.wallet,
                    invested: invested,
                    unrealized: unrealized,
                    charges: portfolio.charges,
                    netPnl: netPnl,
                    roiFraction: roiFraction,
                    roiBps: roiBps,
                    onTopUp: () => context.pushNamed(RouteNames.topUp),
                  ).animatedEntrance(context, delayMs: AppMotion.stagger(0)),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      for (var i = 0; i < MarketSegment.values.length; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i < MarketSegment.values.length - 1
                                  ? AppSpacing.sm
                                  : 0,
                            ),
                            child:
                                _SegmentTile(
                                  segment: MarketSegment.values[i],
                                  onTrade: () => _openMarkets(
                                    context,
                                    MarketSegment.values[i],
                                  ),
                                ).animatedEntrance(
                                  context,
                                  delayMs: AppMotion.stagger(i + 1),
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SurfaceCard(
                    onTap: () => context.pushNamed(RouteNames.quiz),
                    child: Row(
                      children: [
                        AppIcon.hero(
                          AppIcons.quiz,
                          color: context.colors.brandPrimary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.dailyQuiz,
                                style: context.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                AppStrings.quizzes,
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        AppIcon.list(
                          AppIcons.chevron,
                          color: context.colors.textTertiary,
                          matchTextDirection: true,
                        ),
                      ],
                    ),
                  ).animatedEntrance(context, delayMs: AppMotion.stagger(4)),
                  const SizedBox(height: AppSpacing.md),
                  _NavRow(
                    icon: AppIcons.book,
                    title: AppStrings.courses,
                    subtitle: AppStrings.basicCourseBody,
                    onTap: () => context.goNamed(RouteNames.learn),
                  ).animatedEntrance(context, delayMs: AppMotion.stagger(5)),
                  const SizedBox(height: AppSpacing.sm),
                  _NavRow(
                    icon: AppIcons.refer,
                    title: AppStrings.referEarn,
                    subtitle: AppStrings.referBody,
                    onTap: () => context.pushNamed(RouteNames.refer),
                  ).animatedEntrance(context, delayMs: AppMotion.stagger(6)),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openMarkets(BuildContext context, MarketSegment segment) {
    context.goNamed(
      RouteNames.markets,
      queryParameters: {'segment': segment.name},
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({
    required this.segment,
    required this.onTrade,
  });

  final MarketSegment segment;
  final VoidCallback onTrade;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = segment.color(colors);
    return SurfaceCard(
      padding: AppSpacing.cardCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppIcon.hero(segment.icon, color: accent),
          const SizedBox(height: AppSpacing.sm),
          Text(
            segment.tradingTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: AppStrings.trade,
            tone: ButtonTone.brand,
            onPressed: onTrade,
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          AppIcon.list(icon, color: context.colors.brandPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          AppIcon.list(
            AppIcons.chevron,
            color: context.colors.textTertiary,
            matchTextDirection: true,
          ),
        ],
      ),
    );
  }
}
