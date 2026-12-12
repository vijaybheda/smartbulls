import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/app/theme/app_typography.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/models/quote.dart';
import 'package:smartbulls/shared/ui/atoms/price_text.dart';
import 'package:smartbulls/shared/ui/molecules/change_text.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

/// LTP and day change for one symbol via [BlocSelector].
class LiveQuotePrice extends StatelessWidget {
  const LiveQuotePrice({
    required this.symbol,
    this.alignStart = false,
    super.key,
  });

  final String symbol;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketBloc, MarketState, Quote?>(
      selector: (state) => state.quoteFor(symbol),
      builder: (context, quote) => quote == null
          ? const _Pending()
          : QuotePrice(quote: quote, alignStart: alignStart),
    );
  }
}

class QuotePrice extends StatelessWidget {
  const QuotePrice({required this.quote, this.alignStart = false, super.key});

  final Quote quote;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        PriceText(
          price: quote.ltp,
          direction: quote.direction,
          seq: quote.seq,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: ChangeText(amount: quote.change, bps: quote.changeBps),
        ),
      ],
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending();

  @override
  Widget build(BuildContext context) => Text(
        AppStrings.ltp,
        style: AppTypography.ticker(
          size: 15,
          color: context.colors.textTertiary,
        ),
      );
}