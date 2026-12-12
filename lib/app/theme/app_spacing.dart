import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  static const double quoteRowHeight = 68;
  static const double avatarSize = 36;
  static const double avatarSizeLarge = 48;
  static const double iconSize = 20;
  static const double iconSizeSmall = 16;
  static const double iconTileSize = 40;
  static const double tabUnderline = 2;
  static const double hairline = 1;
  static const double bottomNavHeight = 72;
  static const double floatingNavHeight = 64;
  static const double floatingNavMargin = 16;
  static const double floatingNavBlur = 20;
  static const double navVeilHeight = 48;
  /// Slim scroll tail under floating dock (rows sit under frosted pill).
  static const double bottomCtaPadding = floatingNavMargin + lg;
  static const double heroCardMinHeight = 180;
  static const double illustrationSize = 112;
  static const double onboardingIconWell = 112;
  static const double otpBox = 48;

  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets card = EdgeInsets.all(lg);
  static const EdgeInsets cardCompact = EdgeInsets.all(md);
  static const EdgeInsets row = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(lg, md, lg, xl);
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
  static const EdgeInsets modalPadding = EdgeInsets.fromLTRB(lg, sm, lg, xl);
  static const EdgeInsets gapVerticalMd = EdgeInsets.only(top: md);
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;

  static const BorderRadius small = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(md));
  static const BorderRadius large = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xLarge = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration priceFlash = Duration(milliseconds: 350);
  static const Duration pageEntrance = Duration(milliseconds: 500);
  static const Duration otpResend = Duration(seconds: 56);
}
