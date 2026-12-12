import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';

/// Change in basis points (1% = 100 bps).
class BasisPoints extends Equatable {
  const BasisPoints(this.value);

  final int value;

  static const BasisPoints zero = BasisPoints(0);

  static BasisPoints of(Money change, Money base) {
    if (base.isZero) return zero;
    return BasisPoints((change.paise * 10000) ~/ base.paise);
  }

  double get asPercent => value / 100.0;

  @override
  List<Object> get props => [value];
}
