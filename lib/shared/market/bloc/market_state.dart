import 'package:equatable/equatable.dart';
import 'package:smartbulls/shared/market/models/instrument.dart';
import 'package:smartbulls/shared/market/models/market_snapshot.dart';
import 'package:smartbulls/shared/market/models/quote.dart';

sealed class MarketState extends Equatable {
  const MarketState();

  Quote? quoteFor(String symbol) => null;

  @override
  List<Object?> get props => [];
}

final class MarketLoading extends MarketState {
  const MarketLoading();
}

final class MarketFailure extends MarketState {
  const MarketFailure({this.message});
  final String? message;

  @override
  List<Object?> get props => [message];
}

final class MarketLive extends MarketState {
  const MarketLive({
    required this.instruments,
    required this.snapshot,
  });

  final List<Instrument> instruments;
  final MarketSnapshot snapshot;

  @override
  Quote? quoteFor(String symbol) => snapshot.quoteFor(symbol);

  @override
  List<Object?> get props => [snapshot];
}