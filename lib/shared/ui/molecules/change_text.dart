import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/app/theme/app_typography.dart';
import 'package:smartbulls/core/money/basis_points.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

/// Signed change in gain/loss colour, e.g. `+12.35 (+0.42%)`.
class ChangeText extends StatelessWidget {
  const ChangeText({
    required this.bps,
    this.amount,
    this.size = 12,
    this.color,
    super.key,
  });

  final BasisPoints bps;
  final Money? amount;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final amount = this.amount;
    final percent = MoneyFormatter.percent(bps);
    final sign = amount?.paise ?? bps.value;
    final tone =
        color ??
        (sign > 0
            ? colors.gain
            : sign < 0
            ? colors.loss
            : colors.textSecondary);
    final text = amount == null
        ? percent
        : '${amount.isPositive ? '+' : ''}'
              '${MoneyFormatter.amount(amount)} ($percent)';
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: AppTypography.ticker(size: size, color: tone),
    );
  }
}
