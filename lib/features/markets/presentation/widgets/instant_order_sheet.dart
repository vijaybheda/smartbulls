import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/segmented_toggle.dart';
import 'package:smartbulls/shared/ui/organisms/floating_nav_bar.dart';

Future<void> showInstantOrderSheet(
  BuildContext context, {
  required Instrument instrument,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Root navigator so the sheet paints above the shell FloatingNavBar.
    useRootNavigator: true,
    builder: (ctx) => InstantOrderSheet(instrument: instrument),
  );
}

class InstantOrderSheet extends StatefulWidget {
  const InstantOrderSheet({required this.instrument, super.key});

  final Instrument instrument;

  @override
  State<InstantOrderSheet> createState() => _InstantOrderSheetState();
}

class _InstantOrderSheetState extends State<InstantOrderSheet> {
  OrderSide _side = OrderSide.buy;
  bool _isMarket = true;
  OrderProduct _product = OrderProduct.intraday;
  int _quantity = 1;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    final instrument = widget.instrument;
    final market = context.watch<MarketBloc>().state;
    final quote = market is MarketLive
        ? market.quoteFor(instrument.symbol)
        : null;
    final ltp = quote?.ltp ?? instrument.prevClose;
    final portfolioRepo = context.read<PortfolioRepository>();
    final step = instrument.segment == MarketSegment.fno
        ? instrument.lotSize
        : 1;
    final margin = ltp.times(_quantity);
    final sideTone = _side == OrderSide.buy ? ButtonTone.buy : ButtonTone.sell;

    return StreamBuilder(
      stream: portfolioRepo.stream,
      initialData: portfolioRepo.current,
      builder: (context, snapshot) {
        final available = snapshot.data!.availableBalance;
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.sm,
            bottom: MediaQuery.viewInsetsOf(context).bottom +
                FloatingNavBar.clearance(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      instrument.symbol,
                      style: text.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: AppIcon.appBar(AppIcons.close),
                  ),
                ],
              ),
              Text(
                instrument.name,
                style: text.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedToggle<OrderSide>(
                options: const [
                  SegmentOption(value: OrderSide.buy, label: AppStrings.buy),
                  SegmentOption(value: OrderSide.sell, label: AppStrings.sell),
                ],
                selected: _side,
                onChanged: (v) => setState(() => _side = v),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedToggle<bool>(
                options: const [
                  SegmentOption(value: true, label: AppStrings.market),
                  SegmentOption(value: false, label: AppStrings.limit),
                ],
                selected: _isMarket,
                onChanged: (v) => setState(() => _isMarket = v),
                dense: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedToggle<OrderProduct>(
                options: const [
                  SegmentOption(
                    value: OrderProduct.intraday,
                    label: AppStrings.intraday,
                  ),
                  SegmentOption(
                    value: OrderProduct.delivery,
                    label: AppStrings.delivery,
                  ),
                  SegmentOption(
                    value: OrderProduct.nrml,
                    label: AppStrings.nrml,
                  ),
                ],
                selected: _product,
                onChanged: (v) => setState(() => _product = v),
                dense: true,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(AppStrings.quantity, style: text.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  IconButton(
                    onPressed: _quantity <= step
                        ? null
                        : () => setState(() => _quantity -= step),
                    icon: Text(
                      MoneyFormatter.minus,
                      style: text.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '$_quantity',
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _quantity += step),
                    icon: AppIcon.list(AppIcons.plus),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: AppStrings.marginRequired,
                      value: MoneyFormatter.format(margin),
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      label: AppStrings.availableBalance,
                      value: MoneyFormatter.format(available),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: AppStrings.placeOrder,
                tone: sideTone,
                isBusy: _busy,
                onPressed: () => _place(context, ltp),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${AppStrings.ltp}: ${MoneyFormatter.format(ltp)}',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _place(BuildContext context, Money ltp) async {
    setState(() => _busy = true);
    final repo = context.read<PortfolioRepository>();
    final instrument = widget.instrument;
    try {
      if (_isMarket) {
        await repo.placeMarketOrder(
          symbol: instrument.symbol,
          side: _side,
          product: _product,
          quantity: _quantity,
          segment: instrument.segment,
        );
      } else {
        await repo.placeLimitOrder(
          symbol: instrument.symbol,
          side: _side,
          product: _product,
          quantity: _quantity,
          limitPrice: ltp,
          segment: instrument.segment,
        );
      }
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.orderPlaced)),
      );
    } on PortfolioOrderException catch (e) {
      if (!context.mounted) return;
      final message = e.message.contains('balance')
          ? AppStrings.insufficientBalance
          : e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelSmall),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: text.titleSmall),
      ],
    );
  }
}
