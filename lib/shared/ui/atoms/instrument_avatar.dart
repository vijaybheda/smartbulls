import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/segment.dart';

/// Cached instrument logo with monogram text fallback (same look as before).
class InstrumentAvatar extends StatelessWidget {
  const InstrumentAvatar({
    required this.instrument,
    this.size = AppSpacing.avatarSize,
    super.key,
  });

  final Instrument instrument;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final segmentColor = switch (instrument.segment) {
      MarketSegment.equity => colors.segmentEquity,
      MarketSegment.fno => colors.segmentFno,
      MarketSegment.crypto => colors.segmentCrypto,
    };
    final monogram = _Monogram(
      text: instrument.monogram,
      color: segmentColor,
      size: size,
    );

    final url = instrument.imageUrl;
    if (url == null || url.isEmpty) {
      return monogram;
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: FastCachedImage(
          url: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          fadeInDuration: AppDurations.fast,
          showErrorLog: false,
          loadingBuilder: (_, __) => monogram,
          errorBuilder: (_, __, ___) => monogram,
        ),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({
    required this.text,
    required this.color,
    required this.size,
  });

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color.withValues(alpha: 0.15),
      foregroundColor: color,
      child: Text(
        text,
        style: context.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
          fontSize: size * 0.32,
        ),
      ),
    );
  }
}
