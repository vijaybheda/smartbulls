import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/segment.dart';

enum OrderSide { buy, sell }

enum OrderType { market, limit, sl }

enum OrderProduct { intraday, delivery, nrml }

enum OrderStatus { pending, executed, cancelled, rejected }

class Order extends Equatable {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.type,
    required this.product,
    required this.quantity,
    required this.status,
    required this.segment,
    required this.createdAt,
    this.limitPrice,
    this.executedPrice,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: OrderSide.values.byName(json['side'] as String),
        type: OrderType.values.byName(json['type'] as String),
        product: OrderProduct.values.byName(json['product'] as String),
        quantity: json['quantity'] as int,
        status: OrderStatus.values.byName(json['status'] as String),
        segment: MarketSegment.values.byName(json['segment'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        limitPrice: json['limitPricePaise'] != null
            ? Money(json['limitPricePaise'] as int)
            : null,
        executedPrice: json['executedPricePaise'] != null
            ? Money(json['executedPricePaise'] as int)
            : null,
      );

  final String id;
  final String symbol;
  final OrderSide side;
  final OrderType type;
  final OrderProduct product;
  final int quantity;
  final OrderStatus status;
  final Money? limitPrice;
  final Money? executedPrice;
  final MarketSegment segment;
  final DateTime createdAt;

  Money reservedMargin(Money fallbackLtp) {
    if (status != OrderStatus.pending) return Money.zero;
    if (side == OrderSide.sell) return Money.zero;
    final price = limitPrice ?? fallbackLtp;
    return price.times(quantity);
  }

  Order copyWith({
    OrderStatus? status,
    Money? executedPrice,
  }) =>
      Order(
        id: id,
        symbol: symbol,
        side: side,
        type: type,
        product: product,
        quantity: quantity,
        status: status ?? this.status,
        segment: segment,
        createdAt: createdAt,
        limitPrice: limitPrice,
        executedPrice: executedPrice ?? this.executedPrice,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'type': type.name,
        'product': product.name,
        'quantity': quantity,
        'status': status.name,
        'segment': segment.name,
        'createdAt': createdAt.toIso8601String(),
        if (limitPrice != null) 'limitPricePaise': limitPrice!.paise,
        if (executedPrice != null) 'executedPricePaise': executedPrice!.paise,
      };

  @override
  List<Object?> get props => [id, status, symbol];
}