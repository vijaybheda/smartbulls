import 'dart:math';

import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/quote.dart';

/// Deterministic price simulator — pure Dart, no timers.
class MockFeedEngine {
  MockFeedEngine({
    required List<Instrument> instruments,
    Random? random,
    DateTime Function()? clock,
  })  : _random = random ?? Random(),
        _clock = clock ?? DateTime.now,
        _symbols = [for (final i in instruments) i.symbol] {
    final now = _clock();
    for (final instrument in instruments) {
      _states[instrument.symbol] = _SymbolState.open(
        instrument,
        _random,
        now,
      );
    }
  }

  static const int circuitBandBps = 2000;

  final Random _random;
  final DateTime Function() _clock;
  final List<String> _symbols;
  final Map<String, _SymbolState> _states = {};
  double _carry = 0;
  int _cursor = 0;

  Iterable<String> get symbols => _symbols;

  Quote quote(String symbol) => _states[symbol]!.quote;

  Map<String, Quote> get quotes => {
        for (final entry in _states.entries) entry.key: entry.value.quote,
      };

  List<Quote> advance({
    required Duration elapsed,
    required double ticksPerSecondPerSymbol,
  }) {
    if (_symbols.isEmpty || ticksPerSecondPerSymbol <= 0) return const [];
    if (elapsed <= Duration.zero) return const [];
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _carry += ticksPerSecondPerSymbol * _symbols.length * seconds;
    final count = _carry.floor();
    _carry -= count;
    final now = _clock();
    final ticked = <Quote>[];
    for (var i = 0; i < count; i++) {
      final symbol = _symbols[_cursor];
      _cursor = (_cursor + 1) % _symbols.length;
      ticked.add(_states[symbol]!.tick(_random, now));
    }
    return ticked;
  }
}

class _SymbolState {
  _SymbolState._(this.instrument, this.quote);

  factory _SymbolState.open(
    Instrument instrument,
    Random random,
    DateTime now,
  ) {
    final close = instrument.prevClose;
    final tick = instrument.tickSize.paise;
    final gapSteps = tick > 0 ? (close.paise * 30 ~/ 10000) ~/ tick : 0;
    final gap = (random.nextInt(gapSteps * 2 + 1) - gapSteps) * tick;
    final open = _clamp(instrument, close.paise + gap);
    final openMoney = Money(open);
    return _SymbolState._(
      instrument,
      Quote(
        symbol: instrument.symbol,
        ltp: openMoney,
        open: openMoney,
        high: openMoney,
        low: openMoney,
        prevClose: close,
        volume: instrument.isTradable ? 1000 + random.nextInt(50000) : 0,
        bid: Money(open - tick),
        ask: Money(open + tick),
        bidQuantity: _depth(instrument, random),
        askQuantity: _depth(instrument, random),
        direction: PriceDirection.flat,
        seq: 0,
        lastTradedAt: now,
      ),
    );
  }

  final Instrument instrument;
  Quote quote;

  Quote tick(Random random, DateTime now) {
    final tick = instrument.tickSize.paise;
    final current = quote.ltp.paise;
    final close = quote.prevClose.paise;
    final maxSteps = tick > 0 ? max(1, current * 4 ~/ 10000 ~/ tick) : 1;
    var steps = random.nextInt(maxSteps * 2 + 1) - maxSteps;
    if (close != 0) {
      final driftBps = (current - close) * 10000 ~/ close;
      if (driftBps > 300) steps -= maxSteps ~/ 2;
      if (driftBps < -300) steps += maxSteps ~/ 2;
    }
    final next = _clamp(instrument, current + steps * tick);
    final direction = next > current
        ? PriceDirection.up
        : next < current
            ? PriceDirection.down
            : PriceDirection.flat;
    final ltp = Money(next);
    return quote = Quote(
      symbol: quote.symbol,
      ltp: ltp,
      open: quote.open,
      high: ltp > quote.high ? ltp : quote.high,
      low: ltp < quote.low ? ltp : quote.low,
      prevClose: quote.prevClose,
      volume: instrument.isTradable
          ? quote.volume + instrument.lotSize * (1 + random.nextInt(500))
          : 0,
      bid: Money(next - tick),
      ask: Money(next + tick),
      bidQuantity: _depth(instrument, random),
      askQuantity: _depth(instrument, random),
      direction: direction,
      seq: quote.seq + 1,
      lastTradedAt: now,
    );
  }

  static int _depth(Instrument instrument, Random random) =>
      instrument.isTradable
          ? instrument.lotSize * (1 + random.nextInt(2000))
          : 0;

  static int _clamp(Instrument instrument, int paise) {
    final tick = instrument.tickSize.paise;
    if (tick <= 0) return paise;
    final close = instrument.prevClose.paise;
    final band = close * MockFeedEngine.circuitBandBps ~/ 10000;
    final lower = ((close - band) / tick).ceil() * tick;
    final upper = ((close + band) / tick).floor() * tick;
    final snapped = (paise / tick).round() * tick;
    return snapped.clamp(max(lower, tick), upper);
  }
}