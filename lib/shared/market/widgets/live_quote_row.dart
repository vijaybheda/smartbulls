import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/widgets/live_quote_price.dart';
import 'package:smartbulls/shared/ui/atoms/instrument_avatar.dart';

/// Instrument row with live price column isolated in a [RepaintBoundary].
class LiveQuoteRow extends StatelessWidget {
  const LiveQuoteRow({
    required this.instrument,
    this.onTap,
    this.leading,
    this.trailing,
    super.key,
  });

  final Instrument instrument;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: _QuoteRowShell(
        instrument: instrument,
        onTap: onTap,
        leading: leading,
        trailing: trailing,
        price: LiveQuotePrice(symbol: instrument.symbol),
      ),
    );
  }
}

class _QuoteRowShell extends StatelessWidget {
  const _QuoteRowShell({
    required this.instrument,
    required this.price,
    this.onTap,
    this.leading,
    this.trailing,
  });

  final Instrument instrument;
  final Widget price;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    final leading = this.leading;
    final trailing = this.trailing;
    return Material(
      color: colors.background,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.quoteRowHeight),
          child: Padding(
            padding: AppSpacing.row,
            child: Row(
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox(width: AppSpacing.sm),
                ],
                InstrumentAvatar(
                  instrument: instrument,
                  size: AppSpacing.avatarSize - 4,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        instrument.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        instrument.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                price,
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}