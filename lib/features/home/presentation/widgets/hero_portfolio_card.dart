import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/core/money/basis_points.dart';
import 'package:smartbulls/shared/ui/molecules/change_text.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';

/// Home / Terminal hero — ROI ring, virtual balance, P&L strip, top-up.
class HeroPortfolioCard extends StatelessWidget {
  const HeroPortfolioCard({
    required this.balance,
    required this.netPnl,
    required this.invested,
    required this.unrealized,
    required this.charges,
    required this.onTopUp,
    this.roiFraction = 0,
    this.roiBps = BasisPoints.zero,
    super.key,
  });

  final Money balance;
  final Money netPnl;
  final Money invested;
  final Money unrealized;
  final Money charges;
  final VoidCallback onTopUp;
  final double roiFraction;
  final BasisPoints roiBps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    final pnlColor = netPnl.isNegative
        ? colors.loss
        : netPnl.isPositive
        ? colors.gain
        : colors.textSecondary;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: CustomPaint(
                  painter: _RoiRingPainter(
                    progress: roiFraction.clamp(0.0, 1.0),
                    track: colors.border,
                    fill: colors.brandPrimary,
                  ),
                  child: Center(
                    child: Text(
                      '${AppStrings.roiLabel}\n${(roiFraction * 100).toStringAsFixed(2)}%',
                      textAlign: TextAlign.center,
                      style: text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.virtualBalance,
                            style: text.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onTopUp,
                          style: TextButton.styleFrom(
                            foregroundColor: colors.onBrand,
                            backgroundColor: colors.brandPrimaryDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            AppStrings.topUp,
                            style: text.labelSmall?.copyWith(
                              color: colors.onBrand,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      MoneyFormatter.format(balance),
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          '${AppStrings.netPnl} ',
                          style: text.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        ChangeText(
                          amount: netPnl,
                          bps: roiBps,
                          size: 12,
                          color: pnlColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _Stat(
                label: AppStrings.invested,
                value: MoneyFormatter.format(invested),
              ),
              _Stat(
                label: AppStrings.unrealizedPnl,
                value: MoneyFormatter.format(unrealized, signed: true),
                valueColor: unrealized.isNegative
                    ? colors.loss
                    : unrealized.isPositive
                    ? colors.gain
                    : null,
              ),
              _Stat(
                label: AppStrings.charges,
                value: MoneyFormatter.format(-charges.abs()),
                valueColor: colors.loss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    final colors = context.colors;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.labelSmall?.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            textAlign: TextAlign.center,
            style: text.titleSmall?.copyWith(
              color: valueColor ?? colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoiRingPainter extends CustomPainter {
  _RoiRingPainter({
    required this.progress,
    required this.track,
    required this.fill,
  });

  final double progress;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = fill
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * (progress <= 0 ? 0.001 : progress),
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RoiRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill;
}
