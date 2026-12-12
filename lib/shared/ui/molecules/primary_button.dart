import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

enum ButtonTone { neutral, buy, sell, brand }

/// Full-width primary action with busy spinner via [AnimatedSwitcher].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.tone = ButtonTone.neutral,
    this.isBusy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = switch (tone) {
      ButtonTone.neutral => colors.textPrimary,
      ButtonTone.buy => colors.gain,
      ButtonTone.sell => colors.loss,
      ButtonTone.brand => colors.brandPrimary,
    };
    final foreground = switch (tone) {
      ButtonTone.neutral => colors.background,
      ButtonTone.buy || ButtonTone.sell || ButtonTone.brand => colors.onBrand,
    };
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: isBusy
            ? background.withValues(alpha: 0.7)
            : colors.surfaceMuted,
        disabledForegroundColor: isBusy ? foreground : colors.textTertiary,
      ),
      child: AnimatedSwitcher(
        duration: AppDurations.fast,
        child: isBusy
            ? SizedBox.square(
                key: const ValueKey('busy'),
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Text(label, key: const ValueKey('label')),
      ),
    );
  }
}
