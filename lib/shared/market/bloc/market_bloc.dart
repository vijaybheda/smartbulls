import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartbulls/shared/market/bloc/market_event.dart';
import 'package:smartbulls/shared/market/bloc/market_state.dart';
import 'package:smartbulls/shared/market/models/market_snapshot.dart';
import 'package:smartbulls/shared/market/repositories/market_data_repository.dart';

export 'market_event.dart';
export 'market_state.dart';

/// App-wide market feed; rows select per-symbol quotes to limit rebuilds.
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  MarketBloc(this._market) : super(const MarketLoading()) {
    on<MarketStarted>(_onStarted, transformer: restartable());
    on<MarketPaused>((_, _) => _market.pause());
    on<MarketResumed>((_, _) => _market.resume());
    on<MarketTickRateChanged>(
      (event, _) => _market.setTicksPerSecond(event.ticksPerSecond),
    );
  }

  final MarketDataRepository _market;

  Future<void> _onStarted(
    MarketStarted event,
    Emitter<MarketState> emit,
  ) async {
    emit(const MarketLoading());
    try {
      final instruments = await _market.start();
      await emit.forEach<MarketSnapshot>(
        _market.snapshots,
        onData: (snapshot) => MarketLive(
          instruments: instruments,
          snapshot: snapshot,
        ),
      );
    } on Object catch (_) {
      emit(const MarketFailure());
    }
  }
}