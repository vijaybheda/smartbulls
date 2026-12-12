import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    super.key,
  });

  final AppIconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.row,
          child: Row(
            children: [
              AppIcon.list(icon, color: colors.textSecondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleSmall,
                ),
              ),
              trailing ??
                  AppIcon.list(
                    AppIcons.chevron,
                    color: colors.textTertiary,
                    matchTextDirection: true,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
