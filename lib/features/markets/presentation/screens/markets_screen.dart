import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/features/markets/presentation/widgets/instant_order_sheet.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/market_segment_ui.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/market/widgets/live_quote_row.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/live_dot.dart';
import 'package:smartbulls/shared/ui/molecules/search_field.dart';
import 'package:smartbulls/shared/ui/molecules/segmented_toggle.dart';
import 'package:smartbulls/shared/ui/molecules/underline_tabs.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/organisms/floating_nav_bar.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

enum _MarketsSubTab { watchlist, orders, positions }

/// Flat pager: Equity[W/O/P] → F&O[W/O/P] → Crypto[W/O/P] so one continuous
/// horizontal swipe crosses nested tabs then the next segment (and reverse).
class MarketsScreen extends StatefulWidget {
  const MarketsScreen({super.key});

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  static const _segments = MarketSegment.values;
  static const _subTabs = _MarketsSubTab.values;

  late final PageController _pageController;
  MarketSegment _segment = MarketSegment.equity;
  _MarketsSubTab _subTab = _MarketsSubTab.watchlist;
  String _query = '';
  bool _routeSegmentApplied = false;

  int get _pageIndex => _segment.index * _subTabs.length + _subTab.index;

  int _indexFor(MarketSegment segment, _MarketsSubTab sub) =>
      segment.index * _subTabs.length + sub.index;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _pageIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeSegmentApplied) return;
    final raw = GoRouterState.of(context).uri.queryParameters['segment'];
    final parsed = MarketSegmentUi.tryParse(raw);
    if (parsed != null && parsed != _segment) {
      _segment = parsed;
      _subTab = _MarketsSubTab.watchlist;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pageController.hasClients) return;
        _pageController.jumpToPage(_pageIndex);
      });
    }
    _routeSegmentApplied = true;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int page) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      page,
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
    );
  }

  void _onSegmentChanged(MarketSegment segment) {
    final page = _indexFor(segment, _subTab);
    setState(() => _segment = segment);
    _animateTo(page);
  }

  void _onSubTabChanged(int index) {
    final sub = _subTabs[index];
    final page = _indexFor(_segment, sub);
    setState(() => _subTab = sub);
    _animateTo(page);
  }

  void _onPageChanged(int page) {
    final segment = _segments[page ~/ _subTabs.length];
    final sub = _subTabs[page % _subTabs.length];
    if (segment == _segment && sub == _subTab) return;
    setState(() {
      _segment = segment;
      _subTab = sub;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: SegmentedToggle<MarketSegment>(
            options: [
              SegmentOption(
                value: MarketSegment.equity,
                label: AppStrings.equity,
                color: colors.segmentEquity,
              ),
              SegmentOption(
                value: MarketSegment.fno,
                label: AppStrings.fno,
                color: colors.segmentFno,
              ),
              SegmentOption(
                value: MarketSegment.crypto,
                label: AppStrings.crypto,
                color: colors.segmentCrypto,
              ),
            ],
            selected: _segment,
            onChanged: _onSegmentChanged,
          ).animatedEntrance(context),
        ),
        BlocBuilder<MarketBloc, MarketState>(
          builder: (context, state) {
            final live = state is MarketLive;
            return UnderlineTabs(
              labels: const [
                AppStrings.watchlist,
                AppStrings.orders,
                AppStrings.positions,
              ],
              selectedIndex: _subTab.index,
              onSelected: _onSubTabChanged,
              trailing: live
                  ? const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.lg),
                      child: LiveDot(isLive: true),
                    )
                  : null,
            );
          },
        ),
        if (_subTab == _MarketsSubTab.watchlist)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: SearchField(
              hint: AppStrings.searchStocks,
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _segments.length * _subTabs.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, page) {
              final segment = _segments[page ~/ _subTabs.length];
              final sub = _subTabs[page % _subTabs.length];
              return switch (sub) {
                _MarketsSubTab.watchlist => _WatchlistTab(
                    segment: segment,
                    query: _query,
                  ),
                _MarketsSubTab.orders => _OrdersTab(segment: segment),
                _MarketsSubTab.positions => _PositionsTab(segment: segment),
              };
            },
          ),
        ),
      ],
    );
  }
}

class _WatchlistTab extends StatelessWidget {
  const _WatchlistTab({required this.segment, required this.query});

  final MarketSegment segment;
  final String query;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      builder: (context, state) {
        if (state is MarketLoading) {
          return const StateView.loading();
        }
        if (state is MarketFailure) {
          return StateView.error(
            title: AppStrings.errorGeneric,
            onAction: () =>
                context.read<MarketBloc>().add(const MarketStarted()),
          );
        }
        final live = state as MarketLive;
        final instruments = live.instruments
            .where((i) => i.segment == segment && i.matches(query))
            .toList();
        if (instruments.isEmpty) {
          return const StateView.empty(
            title: AppStrings.emptyWatchlist,
            message: AppStrings.emptyWatchlistBody,
          );
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: FloatingNavBar.clearance(context)),
          itemCount: instruments.length,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            indent: AppSpacing.lg,
            color: context.colors.border,
          ),
          itemBuilder: (context, index) {
            final instrument = instruments[index];
            return LiveQuoteRow(
              instrument: instrument,
              onTap: () =>
                  showInstantOrderSheet(context, instrument: instrument),
            ).animatedEntrance(
              context,
              delayMs: AppMotion.stagger(index),
            );
          },
        );
      },
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({required this.segment});

  final MarketSegment segment;

  @override
  Widget build(BuildContext context) {
    final portfolioRepo = context.read<PortfolioRepository>();
    final market = context.watch<MarketBloc>().state;
    MarketSegment segmentFor(String symbol) {
      if (market is MarketLive) {
        final match = market.instruments.where((i) => i.symbol == symbol);
        if (match.isNotEmpty) return match.first.segment;
      }
      return MarketSegment.equity;
    }

    return StreamBuilder(
      stream: portfolioRepo.stream,
      initialData: portfolioRepo.current,
      builder: (context, snapshot) {
        final orders = snapshot.data!.orders.where((o) {
          return o.segment == segment || segmentFor(o.symbol) == segment;
        }).toList();
        if (orders.isEmpty) {
          return const StateView.empty(
            title: AppStrings.noOrders,
            message: AppStrings.empty,
          );
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: FloatingNavBar.clearance(context)),
          itemCount: orders.length,
          separatorBuilder: (_, _) =>
              Divider(height: 1, color: context.colors.border),
          itemBuilder: (context, index) => _OrderRow(order: orders[index]),
        );
      },
    );
  }
}

class _PositionsTab extends StatelessWidget {
  const _PositionsTab({required this.segment});

  final MarketSegment segment;

  @override
  Widget build(BuildContext context) {
    final portfolioRepo = context.read<PortfolioRepository>();
    final market = context.watch<MarketBloc>().state;
    MarketSegment segmentFor(String symbol) {
      if (market is MarketLive) {
        final match = market.instruments.where((i) => i.symbol == symbol);
        if (match.isNotEmpty) return match.first.segment;
      }
      return MarketSegment.equity;
    }

    return StreamBuilder(
      stream: portfolioRepo.stream,
      initialData: portfolioRepo.current,
      builder: (context, snapshot) {
        final holdings = snapshot.data!.holdings
            .where((h) => segmentFor(h.symbol) == segment)
            .toList();
        if (holdings.isEmpty) {
          return const StateView.empty(title: AppStrings.noPositions);
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: FloatingNavBar.clearance(context)),
          itemCount: holdings.length,
          separatorBuilder: (_, _) =>
              Divider(height: 1, color: context.colors.border),
          itemBuilder: (context, index) {
            final h = holdings[index];
            Instrument? instrument;
            if (market is MarketLive) {
              for (final i in market.instruments) {
                if (i.symbol == h.symbol) {
                  instrument = i;
                  break;
                }
              }
            }
            if (instrument != null) {
              return LiveQuoteRow(
                instrument: instrument,
                trailing: TextButton(
                  onPressed: () => _squareOff(context, h.symbol),
                  child: Text(AppStrings.squareOff),
                ),
              );
            }
            return ListTile(
              title: Text(h.symbol),
              subtitle: Text('${h.quantity} shares'),
              trailing: TextButton(
                onPressed: () => _squareOff(context, h.symbol),
                child: Text(AppStrings.squareOff),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _squareOff(BuildContext context, String symbol) async {
    try {
      await context.read<PortfolioRepository>().squareOff(symbol);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.orderPlaced)),
      );
    } on PortfolioOrderException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    final colors = context.colors;
    final price = order.executedPrice ?? order.limitPrice;
    return ListTile(
      contentPadding: AppSpacing.row,
      title: Text('${order.side.name.toUpperCase()} ${order.symbol}'),
      subtitle: Text(
        '${order.product.name} · ${order.status.name} · qty ${order.quantity}',
        style: text.bodySmall,
      ),
      trailing: order.status == OrderStatus.pending
          ? TextButton(
              onPressed: () => _cancel(context),
              child: Text(AppStrings.cancel),
            )
          : Text(
              price == null ? '—' : MoneyFormatter.format(price),
              style: text.titleSmall?.copyWith(
                color: order.side == OrderSide.buy ? colors.gain : colors.loss,
              ),
            ),
    );
  }

  Future<void> _cancel(BuildContext context) async {
    try {
      await context.read<PortfolioRepository>().cancelOrder(order.id);
    } on PortfolioOrderException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }
}
