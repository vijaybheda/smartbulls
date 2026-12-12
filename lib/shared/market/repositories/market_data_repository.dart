import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/market/models/market_snapshot.dart';
import 'package:smartbulls/shared/market/models/quote.dart';
import 'package:smartbulls/shared/market/repositories/mock_feed_engine.dart';
import 'package:smartbulls/shared/market/repositories/price_source.dart';

class CatalogLoadFailure implements Exception {
  const CatalogLoadFailure(this.cause);
  final Object cause;
  @override
  String toString() => 'CatalogLoadFailure($cause)';
}

abstract final class _FeedTimings {
  static const Duration feedInterval = Duration(milliseconds: 50);
  static const Duration snapshotThrottle = Duration(milliseconds: 16);
  static const double defaultTicksPerSecond = 1;
}

/// Single source of simulated market prices.
class MarketDataRepository implements PriceSource {
  MarketDataRepository({
    AssetBundle? bundle,
    Random? random,
    double initialTicksPerSecond = _FeedTimings.defaultTicksPerSecond,
  })  : _bundle = bundle ?? rootBundle,
        _random = random,
        _config = BehaviorSubject.seeded(
          FeedConfig(ticksPerSecond: initialTicksPerSecond),
        );

  static const String instrumentsAsset = 'assets/seed/instruments.json';

  final AssetBundle _bundle;
  final Random? _random;
  final BehaviorSubject<FeedConfig> _config;
  final BehaviorSubject<MarketSnapshot> _snapshots = BehaviorSubject();
  final Map<String, BehaviorSubject<Quote>> _quoteSubjects = {};
  final Map<String, Quote> _quotes = {};
  final Map<String, Instrument> _instruments = {};

  MockFeedEngine? _engine;
  Timer? _timer;
  int _lastTimerTick = 0;
  int _version = 0;
  int _windowTicks = 0;
  Duration _windowElapsed = Duration.zero;
  double _measuredRate = 0;
  bool _started = false;

  List<Instrument> get instruments => _instruments.values.toList();

  Instrument? instrument(String symbol) => _instruments[symbol];

  FeedConfig get config => _config.value;

  Stream<MarketSnapshot> get snapshots => _snapshots.stream.throttleTime(
        _FeedTimings.snapshotThrottle,
        trailing: true,
      );

  MarketSnapshot? get latestSnapshot => _snapshots.valueOrNull;

  @override
  Quote? quote(String symbol) => _quotes[symbol];

  @override
  bool isTradable(String symbol) => _instruments[symbol]?.isTradable ?? false;

  Stream<Quote> watch(String symbol) =>
      _quoteSubjects[symbol]?.stream ?? const Stream.empty();

  Future<List<Instrument>> start() async {
    if (_started) return instruments;
    final loaded = await _loadInstruments();
    final engine = MockFeedEngine(instruments: loaded, random: _random);
    _engine = engine;
    for (final instrument in loaded) {
      _instruments[instrument.symbol] = instrument;
      final q = engine.quote(instrument.symbol);
      _quotes[instrument.symbol] = q;
      _quoteSubjects[instrument.symbol] = BehaviorSubject.seeded(q);
    }
    _started = true;
    _emitSnapshot();
    _timer = Timer.periodic(_FeedTimings.feedInterval, _onTimer);
    return loaded;
  }

  void pause() => setPaused(paused: true);

  void resume() => setPaused(paused: false);

  void setPaused({required bool paused}) {
    if (_config.isClosed || config.isPaused == paused) return;
    _config.add(config.copyWith(isPaused: paused));
    _emitSnapshot();
  }

  void setTicksPerSecond(double ticksPerSecond) {
    if (_config.isClosed || ticksPerSecond <= 0) return;
    _config.add(config.copyWith(ticksPerSecond: ticksPerSecond));
    _emitSnapshot();
  }

  Future<void> dispose() async {
    _timer?.cancel();
    _timer = null;
    await Future.wait<void>([
      for (final subject in _quoteSubjects.values) subject.close(),
      _snapshots.close(),
      _config.close(),
    ]);
    _quoteSubjects.clear();
    _started = false;
  }

  Future<List<Instrument>> _loadInstruments() async {
    try {
      final raw = await _bundle.loadString(instrumentsAsset);
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final item in list)
          Instrument.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return _fallbackInstruments();
    }
  }

  List<Instrument> _fallbackInstruments() => [
        Instrument(
          symbol: 'RELIANCE',
          name: 'Reliance Industries',
          segment: MarketSegment.equity,
          prevClose: Money.fromRupees(2450.50),
          tickSize: Money.fromRupees(0.05),
        ),
        Instrument(
          symbol: 'NIFTY FUT',
          name: 'Nifty 50 Futures',
          segment: MarketSegment.fno,
          prevClose: Money.fromRupees(24150),
          tickSize: Money.fromRupees(0.05),
          lotSize: 25,
        ),
        Instrument(
          symbol: 'BTCINR',
          name: 'Bitcoin INR',
          segment: MarketSegment.crypto,
          prevClose: Money.fromRupees(6250000),
          tickSize: Money.fromRupees(1),
        ),
      ];

  void _onTimer(Timer timer) {
    final intervals = timer.tick - _lastTimerTick;
    _lastTimerTick = timer.tick;
    final engine = _engine;
    if (engine == null || config.isPaused) return;
    final elapsed = _FeedTimings.feedInterval * intervals;
    final ticked = engine.advance(
      elapsed: elapsed,
      ticksPerSecondPerSymbol: config.ticksPerSecond,
    );
    _measure(ticked.length, elapsed);
    if (ticked.isEmpty) return;
    for (final q in ticked) {
      _quotes[q.symbol] = q;
      _quoteSubjects[q.symbol]?.add(q);
    }
    _emitSnapshot();
  }

  void _measure(int ticks, Duration elapsed) {
    _windowTicks += ticks;
    _windowElapsed += elapsed;
    if (_windowElapsed < const Duration(seconds: 1)) return;
    final seconds =
        _windowElapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _measuredRate = _windowTicks / seconds;
    _windowTicks = 0;
    _windowElapsed = Duration.zero;
  }

  void _emitSnapshot() {
    if (_snapshots.isClosed) return;
    _snapshots.add(
      MarketSnapshot(
        quotes: Map.unmodifiable(_quotes),
        version: ++_version,
        config: config,
        measuredTicksPerSecond: config.isPaused ? 0 : _measuredRate,
      ),
    );
  }
}