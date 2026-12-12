import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

/// Loading (shimmer), error with retry, and empty states.
class StateView extends StatelessWidget {
  const StateView.loading({super.key})
      : _kind = _Kind.loading,
        title = null,
        message = null,
        icon = null,
        actionLabel = null,
        onAction = null;

  const StateView.error({
    required String this.title,
    required VoidCallback this.onAction,
    this.message,
    this.icon,
    super.key,
  })  : _kind = _Kind.error,
        actionLabel = AppStrings.retry;

  const StateView.empty({
    required String this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : _kind = _Kind.empty;

  final _Kind _kind;
  final String? title;
  final String? message;
  final AppIconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (_kind == _Kind.loading) {
      return const Center(child: _LoadingShimmer());
    }
    final colors = context.colors;
    final text = context.textTheme;
    final title = this.title;
    final message = this.message;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    final glyph = icon ??
        (_kind == _Kind.error ? AppIcons.error : AppIcons.info);
    final glyphColor =
        _kind == _Kind.error ? colors.loss : colors.brandPrimary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.brandMuted,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AppIcon.empty(glyph, color: glyphColor),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (title != null)
              Text(
                title,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: text.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Shimmer.fromColors(
        baseColor: colors.shimmerBase,
        highlightColor: colors.shimmerHighlight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                borderRadius: AppRadius.large,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              height: 16,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                borderRadius: AppRadius.small,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              height: 16,
              width: 180,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                borderRadius: AppRadius.small,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              height: 72,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                borderRadius: AppRadius.large,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Kind { loading, error, empty }
