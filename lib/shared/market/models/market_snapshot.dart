import 'package:equatable/equatable.dart';
import 'package:smartbulls/shared/market/models/quote.dart';

class FeedConfig extends Equatable {
  const FeedConfig({required this.ticksPerSecond, this.isPaused = false});

  final double ticksPerSecond;
  final bool isPaused;

  FeedConfig copyWith({double? ticksPerSecond, bool? isPaused}) => FeedConfig(
        ticksPerSecond: ticksPerSecond ?? this.ticksPerSecond,
        isPaused: isPaused ?? this.isPaused,
      );

  @override
  List<Object> get props => [ticksPerSecond, isPaused];
}

/// All quotes at one instant for consistent cross-screen values.
class MarketSnapshot extends Equatable {
  const MarketSnapshot({
    required this.quotes,
    required this.version,
    required this.config,
    required this.measuredTicksPerSecond,
  });

  final Map<String, Quote> quotes;
  final int version;
  final FeedConfig config;
  final double measuredTicksPerSecond;

  Quote? quoteFor(String symbol) => quotes[symbol];

  @override
  List<Object> get props => [version, config, measuredTicksPerSecond];
}