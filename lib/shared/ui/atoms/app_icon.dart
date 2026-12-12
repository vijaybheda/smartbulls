import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

/// SmartBulls icon vocabulary — [HugeIcons] stroke-rounded glyphs.
///
/// Screens reference intents ([AppIcons.home]), never raw package symbols.
typedef AppIconData = List<List<dynamic>>;

abstract final class AppIcons {
  static const AppIconData home = HugeIcons.strokeRoundedHome01;
  static const AppIconData markets = HugeIcons.strokeRoundedChartCandlestick;
  static const AppIconData portfolio = HugeIcons.strokeRoundedBriefcase01;
  static const AppIconData learn = HugeIcons.strokeRoundedMortarboard01;
  static const AppIconData bell = HugeIcons.strokeRoundedBell;
  static const AppIconData user = HugeIcons.strokeRoundedUser;
  static const AppIconData search = HugeIcons.strokeRoundedSearch01;
  static const AppIconData back = HugeIcons.strokeRoundedArrowLeft01;
  static const AppIconData close = HugeIcons.strokeRoundedCancel01;
  static const AppIconData check = HugeIcons.strokeRoundedTick02;
  static const AppIconData plus = HugeIcons.strokeRoundedAdd01;
  static const AppIconData wallet = HugeIcons.strokeRoundedWallet01;
  static const AppIconData share = HugeIcons.strokeRoundedShare01;
  static const AppIconData copy = HugeIcons.strokeRoundedCopy01;
  static const AppIconData chevron = HugeIcons.strokeRoundedArrowRight01;
  static const AppIconData up = HugeIcons.strokeRoundedArrowUpRight01;
  static const AppIconData down = HugeIcons.strokeRoundedArrowDownRight01;
  static const AppIconData basket = HugeIcons.strokeRoundedShoppingBasket01;
  static const AppIconData book = HugeIcons.strokeRoundedBookOpen01;
  static const AppIconData quiz = HugeIcons.strokeRoundedClipboardList;
  static const AppIconData trophy = HugeIcons.strokeRoundedTrophy;
  static const AppIconData help = HugeIcons.strokeRoundedHelpCircle;
  static const AppIconData settings = HugeIcons.strokeRoundedSettings01;
  static const AppIconData logout = HugeIcons.strokeRoundedLogout01;
  static const AppIconData edit = HugeIcons.strokeRoundedPencilEdit01;
  static const AppIconData lock = HugeIcons.strokeRoundedSquareLock01;
  static const AppIconData phone = HugeIcons.strokeRoundedSmartPhone01;
  static const AppIconData mail = HugeIcons.strokeRoundedMail01;
  static const AppIconData key = HugeIcons.strokeRoundedKey01;
  static const AppIconData image = HugeIcons.strokeRoundedImage01;
  static const AppIconData info = HugeIcons.strokeRoundedInformationCircle;
  static const AppIconData error = HugeIcons.strokeRoundedAlertCircle;
  static const AppIconData success = HugeIcons.strokeRoundedCheckmarkCircle02;
  static const AppIconData refer = HugeIcons.strokeRoundedUserAdd01;
  static const AppIconData darkMode = HugeIcons.strokeRoundedMoon02;
  static const AppIconData support = HugeIcons.strokeRoundedCustomerService01;
  static const AppIconData faq = HugeIcons.strokeRoundedHelpCircle;
  static const AppIconData about = HugeIcons.strokeRoundedInformationCircle;
  static const AppIconData gift = HugeIcons.strokeRoundedGift;
}

/// Role-based icon sizes — screens never pass raw magic numbers.
abstract final class AppIconSize {
  static const double nav = 22;
  static const double list = 20;
  static const double appBar = 22;
  static const double field = 16;
  static const double hero = 30;
  /// Fills ~half of [AppSpacing.onboardingIconWell] so the glyph reads clearly.
  static const double onboarding = 52;
  static const double empty = 48;
}

/// Stroke weights paired with [AppIconSize] roles.
abstract final class AppIconStroke {
  static const double nav = 1.7;
  static const double navSelected = 2.1;
  static const double list = 1.6;
  static const double appBar = 1.8;
  static const double field = 1.5;
  static const double hero = 1.8;
  static const double onboarding = 1.9;
  static const double empty = 1.5;
}

/// Themed [HugeIcon] wrapper — color defaults to [context.colors.textPrimary].
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size = AppSpacing.iconSize,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  });

  const AppIcon.nav(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    bool selected = false,
    super.key,
  }) : size = AppIconSize.nav,
       strokeWidth = selected ? AppIconStroke.navSelected : AppIconStroke.nav;

  const AppIcon.list(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.list,
       strokeWidth = AppIconStroke.list;

  const AppIcon.appBar(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.appBar,
       strokeWidth = AppIconStroke.appBar;

  const AppIcon.field(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.field,
       strokeWidth = AppIconStroke.field;

  const AppIcon.hero(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.hero,
       strokeWidth = AppIconStroke.hero;

  const AppIcon.onboarding(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.onboarding,
       strokeWidth = AppIconStroke.onboarding;

  const AppIcon.empty(
    this.icon, {
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    super.key,
  }) : size = AppIconSize.empty,
       strokeWidth = AppIconStroke.empty;

  final AppIconData icon;
  final double size;
  final Color? color;
  final double? strokeWidth;
  final String? semanticLabel;
  final bool matchTextDirection;

  /// Constrained [prefixIcon] for [InputDecoration] — avoids Material 48dp blow-up.
  static Widget inputPrefix(
    AppIconData icon, {
    Color? color,
  }) {
    return UnconstrainedBox(
      child: SizedBox(
        width: AppIconSize.field,
        height: AppIconSize.field,
        child: AppIcon.field(icon, color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Prefer ambient [IconTheme] (e.g. white on green AppBar) over textPrimary.
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? context.colors.textPrimary;
    final iconWidget = HugeIcon(
      icon: icon,
      size: size,
      color: resolvedColor,
      strokeWidth: strokeWidth,
      matchTextDirection: matchTextDirection,
    );
    if (semanticLabel == null) return iconWidget;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: iconWidget,
    );
  }
}
