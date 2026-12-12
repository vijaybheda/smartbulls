import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/features/home/presentation/widgets/hero_portfolio_card.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/market_segment_ui.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/portfolio/models/holding.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/models/portfolio.dart';
import 'package:smartbulls/shared/portfolio/portfolio_analytics.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/molecules/underline_tabs.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  late final PageController _pageController = PageController();
  int _tab = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    setState(() => _tab = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final portfolioRepo = context.read<PortfolioRepository>();
    return StreamBuilder<Portfolio>(
      stream: portfolioRepo.stream,
      initialData: portfolioRepo.current,
      builder: (context, snapshot) {
        final portfolio = snapshot.data ?? Portfolio.initial;
        return BlocBuilder<MarketBloc, MarketState>(
          builder: (context, market) {
            QuoteLookup quoteFor = (_) => null;
            SegmentLookup segmentFor = (_) => MarketSegment.equity;
            if (market is MarketLive) {
              quoteFor = market.quoteFor;
              segmentFor = (symbol) {
                for (final i in market.instruments) {
                  if (i.symbol == symbol) return i.segment;
                }
                return MarketSegment.equity;
              };
            }

            final invested = PortfolioAnalytics.invested(portfolio);
            final unrealized = PortfolioAnalytics.unrealized(
              portfolio,
              quoteFor,
            );
            final netPnl = PortfolioAnalytics.netPnl(portfolio, quoteFor);
            final roiBps = PortfolioAnalytics.roi(portfolio, quoteFor);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: HeroPortfolioCard(
                    balance: portfolio.availableBalance,
                    netPnl: netPnl,
                    invested: invested,
                    unrealized: unrealized,
                    charges: portfolio.charges,
                    roiFraction: PortfolioAnalytics.roiProgress(roiBps),
                    roiBps: roiBps,
                    onTopUp: () => context.pushNamed(RouteNames.topUp),
                  ).animatedEntrance(context),
                ),
                UnderlineTabs(
                  labels: const [
                    AppStrings.positions,
                    AppStrings.orders,
                    AppStrings.segmentSummary,
                  ],
                  selectedIndex: _tab,
                  onSelected: _goToTab,
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _tab = i),
                    children: [
                      _PositionsTab(
                        holdings: portfolio.holdings,
                        quoteFor: quoteFor,
                        onSquareOff: (symbol) async {
                          try {
                            await portfolioRepo.squareOff(symbol);
                          } on Object catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$e')),
                            );
                          }
                        },
                      ),
                      _OrdersTab(
                        orders: portfolio.orders,
                        onCancel: (id) async {
                          try {
                            await portfolioRepo.cancelOrder(id);
                          } on Object catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$e')),
                            );
                          }
                        },
                      ),
                      _SegmentSummaryTab(
                        portfolio: portfolio,
                        quoteFor: quoteFor,
                        segmentFor: segmentFor,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PositionsTab extends StatelessWidget {
  const _PositionsTab({
    required this.holdings,
    required this.quoteFor,
    required this.onSquareOff,
  });

  final List<Holding> holdings;
  final QuoteLookup quoteFor;
  final ValueChanged<String> onSquareOff;

  @override
  Widget build(BuildContext context) {
    if (holdings.isEmpty) {
      return StateView.empty(
        title: AppStrings.noPositions,
        message: AppStrings.empty,
        actionLabel: AppStrings.trade,
        onAction: () => context.goNamed(RouteNames.markets),
      );
    }
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: holdings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final holding = holdings[index];
        final quote = quoteFor(holding.symbol);
        final ltp = quote?.ltp ?? holding.averageCost;
        final pnl = PortfolioAnalytics.holdingUnrealized(holding, quote);
        final colors = context.colors;
        final pnlColor = pnl.isNegative
            ? colors.loss
            : pnl.isPositive
            ? colors.gain
            : colors.textSecondary;
        return SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      holding.symbol,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    MoneyFormatter.format(ltp),
                    style: context.textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Qty ${holding.quantity} · Avg ${MoneyFormatter.format(holding.averageCost)}',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${AppStrings.unrealizedPnl}: ${MoneyFormatter.format(pnl, signed: true)}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: pnlColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: AppStrings.squareOff,
                tone: ButtonTone.sell,
                onPressed: () => onSquareOff(holding.symbol),
              ),
            ],
          ),
        ).animatedEntrance(context, delayMs: AppMotion.stagger(index));
      },
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.orders,
    required this.onCancel,
  });

  final List<Order> orders;
  final ValueChanged<String> onCancel;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const StateView.empty(
        title: AppStrings.noOrders,
        message: AppStrings.empty,
      );
    }
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final order = orders[index];
        final colors = context.colors;
        final sideColor = order.side == OrderSide.buy
            ? colors.gain
            : colors.loss;
        return SurfaceCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.symbol, style: context.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${order.side.name.toUpperCase()} · ${order.type.name.toUpperCase()} · Qty ${order.quantity}',
                      style: context.textTheme.bodySmall,
                    ),
                    Text(
                      order.status.name.toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: sideColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (order.status == OrderStatus.pending)
                TextButton(
                  onPressed: () => onCancel(order.id),
                  child: Text(
                    AppStrings.cancel,
                    style: TextStyle(color: colors.loss),
                  ),
                ),
            ],
          ),
        ).animatedEntrance(context, delayMs: AppMotion.stagger(index));
      },
    );
  }
}

class _SegmentSummaryTab extends StatelessWidget {
  const _SegmentSummaryTab({
    required this.portfolio,
    required this.quoteFor,
    required this.segmentFor,
  });

  final Portfolio portfolio;
  final QuoteLookup quoteFor;
  final SegmentLookup segmentFor;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: MarketSegment.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final segment = MarketSegment.values[index];
        final color = segment.color(context.colors);
        final pending = PortfolioAnalytics.pendingForSegment(
          portfolio,
          segment,
          segmentFor,
          quoteFor,
        );
        final invested = PortfolioAnalytics.investedForSegment(
          portfolio,
          segment,
          segmentFor,
        );
        final realised = PortfolioAnalytics.realisedForSegment(
          portfolio,
          segment,
          segmentFor,
        );
        final unrealized = PortfolioAnalytics.unrealizedForSegment(
          portfolio,
          segment,
          segmentFor,
          quoteFor,
        );
        final charges = PortfolioAnalytics.chargesForSegment(
          portfolio,
          segment,
          segmentFor,
        );
        final net = PortfolioAnalytics.netForSegment(
          portfolio,
          segment,
          segmentFor,
          quoteFor,
        );

        return SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: AppSpacing.card,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color,
                      color.withValues(alpha: 0.75),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg),
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon.list(segment.icon, color: context.colors.onBrand),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        segment.tradingTitle,
                        style: context.textTheme.titleMedium?.copyWith(
                          color: context.colors.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.inverseSurface,
                        foregroundColor: context.colors.onInverseSurface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        minimumSize: Size.zero,
                      ),
                      onPressed: () => context.goNamed(
                        RouteNames.markets,
                        queryParameters: {'segment': segment.name},
                      ),
                      child: Text(AppStrings.trade),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: AppSpacing.card,
                child: Column(
                  children: [
                    _kv(context, AppStrings.pendingOrderAmount, pending),
                    _kv(context, AppStrings.invested, invested),
                    _kv(
                      context,
                      AppStrings.realizedPnl,
                      realised,
                      signed: true,
                    ),
                    _kv(
                      context,
                      AppStrings.unrealizedPnl,
                      unrealized,
                      signed: true,
                    ),
                    _kv(context, AppStrings.charges, -charges.abs()),
                    _kv(context, AppStrings.netPnl, net, signed: true),
                  ],
                ),
              ),
            ],
          ),
        ).animatedEntrance(context, delayMs: AppMotion.stagger(index));
      },
    );
  }

  Widget _kv(
    BuildContext context,
    String label,
    Money value, {
    bool signed = false,
  }) {
    final colors = context.colors;
    Color? color;
    if (signed) {
      color = value.isNegative
          ? colors.loss
          : value.isPositive
          ? colors.gain
          : null;
    } else if (value.isNegative) {
      color = colors.loss;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textTheme.bodySmall)),
          Text(
            MoneyFormatter.format(value, signed: signed),
            style: context.textTheme.titleSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
