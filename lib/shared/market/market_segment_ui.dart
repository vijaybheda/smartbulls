import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

extension MarketSegmentUi on MarketSegment {
  Color color(AppColors colors) => switch (this) {
        MarketSegment.equity => colors.segmentEquity,
        MarketSegment.fno => colors.segmentFno,
        MarketSegment.crypto => colors.segmentCrypto,
      };

  String get label => switch (this) {
        MarketSegment.equity => AppStrings.equity,
        MarketSegment.fno => AppStrings.fno,
        MarketSegment.crypto => AppStrings.crypto,
      };

  String get tradingTitle => switch (this) {
        MarketSegment.equity => AppStrings.equityTrading,
        MarketSegment.fno => AppStrings.fnoTrading,
        MarketSegment.crypto => AppStrings.cryptoTrading,
      };

  AppIconData get icon => switch (this) {
        MarketSegment.equity => AppIcons.portfolio,
        MarketSegment.fno => AppIcons.markets,
        MarketSegment.crypto => AppIcons.wallet,
      };

  static MarketSegment? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return switch (raw.toLowerCase()) {
      'equity' => MarketSegment.equity,
      'fno' || 'f&o' => MarketSegment.fno,
      'crypto' => MarketSegment.crypto,
      _ => null,
    };
  }
}

Color segmentColorOf(BuildContext context, MarketSegment segment) =>
    segment.color(context.colors);