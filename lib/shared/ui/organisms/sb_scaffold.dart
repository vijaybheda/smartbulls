import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/adaptive/platform_style.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

/// Platform-adaptive scaffold: Cupertino glass chrome on iOS, Material on Android.
class SbScaffold extends StatelessWidget {
  const SbScaffold({
    required this.body,
    this.title,
    this.actions,
    this.showBack = false,
    this.floatingActionButton,
    super.key,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canPop = context.canPop();
    final hasAppBar =
        title != null || showBack || (actions != null && actions!.isNotEmpty);

    Widget? leading;
    if (showBack && canPop) {
      leading = IconButton(
        onPressed: () => context.pop(),
        icon: AppIcon.appBar(
          AppIcons.back,
          color: colors.onBrand,
        ),
      );
    }

    if (!hasAppBar) {
      return AdaptiveScaffold(
        backgroundColor: colors.background,
        useFixedToolbar: false,
        enableBlur: PlatformStyle.usesGlass,
        floatingActionButton: floatingActionButton,
        body: body,
      );
    }

    final materialAppBar = AppBar(
      title: title == null ? null : Text(title!),
      leading: leading,
      automaticallyImplyLeading: false,
      actions: actions,
    );

    final cupertinoBar = CupertinoNavigationBar(
      middle: title == null
          ? null
          : Text(
              title!,
              style: TextStyle(
                color: colors.onBrand,
                fontWeight: FontWeight.w600,
              ),
            ),
      leading: leading,
      trailing: actions == null || actions!.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: actions!),
      backgroundColor: colors.brandPrimaryDark.withValues(alpha: 0.94),
      border: null,
      automaticBackgroundVisibility: false,
    );

    return AdaptiveScaffold(
      backgroundColor: colors.background,
      useFixedToolbar: false,
      enableBlur: PlatformStyle.usesGlass,
      floatingActionButton: floatingActionButton,
      appBar: AdaptiveAppBar(
        title: title,
        leading: leading,
        // Keep Flutter-managed bars so HugeIcons + brand chrome stay consistent.
        useNativeToolbar: false,
        tintColor: colors.onBrand,
        appBar: materialAppBar,
        cupertinoNavigationBar: cupertinoBar,
      ),
      body: body,
    );
  }
}
