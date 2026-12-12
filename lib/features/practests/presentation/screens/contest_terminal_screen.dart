import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

/// Stub contest trading terminal — full terminal UI ships later.
class ContestTerminalScreen extends StatelessWidget {
  const ContestTerminalScreen({required this.contestId, super.key});

  final String contestId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    return SbScaffold(
      showBack: true,
      title: AppStrings.contestTerminal,
      body: ColoredBox(
        color: colors.groupedBackground,
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppIcon.hero(AppIcons.trophy, color: colors.pending),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          '${AppStrings.contestTerminal} · $contestId',
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.loading,
                    style: text.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
