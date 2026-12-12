sealed class MarketEvent {
  const MarketEvent();
}

final class MarketStarted extends MarketEvent {
  const MarketStarted();
}

final class MarketPaused extends MarketEvent {
  const MarketPaused();
}

final class MarketResumed extends MarketEvent {
  const MarketResumed();
}

final class MarketTickRateChanged extends MarketEvent {
  const MarketTickRateChanged(this.ticksPerSecond);

  final double ticksPerSecond;
}