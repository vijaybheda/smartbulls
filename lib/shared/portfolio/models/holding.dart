import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';

/// An open position. Cost is tracked as the exact total paid.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.totalCost,
  });

  factory Holding.fromJson(Map<String, dynamic> json) {
    final quantity = json['quantity'] as int;
    return Holding(
      symbol: json['symbol'] as String,
      quantity: quantity,
      totalCost: Money(json['totalCostPaise'] as int),
    );
  }

  final String symbol;
  final int quantity;
  final Money totalCost;

  Money get averageCost => Money((totalCost.paise / quantity).round());

  Holding copyWith({int? quantity, Money? totalCost}) => Holding(
        symbol: symbol,
        quantity: quantity ?? this.quantity,
        totalCost: totalCost ?? this.totalCost,
      );

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'totalCostPaise': totalCost.paise,
      };

  @override
  List<Object> get props => [symbol, quantity, totalCost];
}