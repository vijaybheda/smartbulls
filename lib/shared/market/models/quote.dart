import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/basis_points.dart';
import 'package:smartbulls/core/money/money.dart';

enum PriceDirection { up, down, flat }

/// Point-in-time quote; [seq] bumps on each tick for flash animations.
class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.open,
    required this.high,
    required this.low,
    required this.prevClose,
    required this.volume,
    required this.bid,
    required this.ask,
    required this.bidQuantity,
    required this.askQuantity,
    required this.direction,
    required this.seq,
    required this.lastTradedAt,
  });

  final String symbol;
  final Money ltp;
  final Money open;
  final Money high;
  final Money low;
  final Money prevClose;
  final int volume;
  final Money bid;
  final Money ask;
  final int bidQuantity;
  final int askQuantity;
  final PriceDirection direction;
  final int seq;
  final DateTime lastTradedAt;

  Money get change => ltp - prevClose;

  BasisPoints get changeBps => BasisPoints.of(change, prevClose);

  @override
  List<Object> get props => [symbol, seq];
}