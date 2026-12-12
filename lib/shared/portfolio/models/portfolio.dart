import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/portfolio/models/holding.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/models/transaction.dart';

class Portfolio extends Equatable {
  const Portfolio({
    required this.wallet,
    required this.sbCoins,
    required this.holdings,
    required this.orders,
    required this.pendingReserved,
    required this.realisedPnl,
    required this.charges,
    required this.transactions,
  });

  static const int initialWalletPaise = 10000000; // ₹1,00,000

  static final Portfolio initial = Portfolio(
    wallet: const Money(initialWalletPaise),
    sbCoins: 0,
    holdings: const [],
    orders: const [],
    pendingReserved: Money.zero,
    realisedPnl: Money.zero,
    charges: Money.zero,
    transactions: const [],
  );

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
        wallet: Money(json['walletPaise'] as int),
        sbCoins: json['sbCoins'] as int? ?? 0,
        holdings: [
          for (final item in (json['holdings'] as List<dynamic>? ?? []))
            Holding.fromJson(item as Map<String, dynamic>),
        ],
        orders: [
          for (final item in (json['orders'] as List<dynamic>? ?? []))
            Order.fromJson(item as Map<String, dynamic>),
        ],
        pendingReserved:
            Money(json['pendingReservedPaise'] as int? ?? 0),
        realisedPnl: Money(json['realisedPnlPaise'] as int? ?? 0),
        charges: Money(json['chargesPaise'] as int? ?? 0),
        transactions: [
          for (final item in (json['transactions'] as List<dynamic>? ?? []))
            Transaction.fromJson(item as Map<String, dynamic>),
        ],
      );

  final Money wallet;
  final int sbCoins;
  final List<Holding> holdings;
  final List<Order> orders;
  final Money pendingReserved;
  final Money realisedPnl;
  final Money charges;
  final List<Transaction> transactions;

  Money get availableBalance => wallet - pendingReserved;

  Holding? holdingFor(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  int heldQuantity(String symbol) => holdingFor(symbol)?.quantity ?? 0;

  Portfolio copyWith({
    Money? wallet,
    int? sbCoins,
    List<Holding>? holdings,
    List<Order>? orders,
    Money? pendingReserved,
    Money? realisedPnl,
    Money? charges,
    List<Transaction>? transactions,
  }) =>
      Portfolio(
        wallet: wallet ?? this.wallet,
        sbCoins: sbCoins ?? this.sbCoins,
        holdings: holdings ?? this.holdings,
        orders: orders ?? this.orders,
        pendingReserved: pendingReserved ?? this.pendingReserved,
        realisedPnl: realisedPnl ?? this.realisedPnl,
        charges: charges ?? this.charges,
        transactions: transactions ?? this.transactions,
      );

  Map<String, dynamic> toJson() => {
        'walletPaise': wallet.paise,
        'sbCoins': sbCoins,
        'holdings': [for (final h in holdings) h.toJson()],
        'orders': [for (final o in orders) o.toJson()],
        'pendingReservedPaise': pendingReserved.paise,
        'realisedPnlPaise': realisedPnl.paise,
        'chargesPaise': charges.paise,
        'transactions': [for (final t in transactions) t.toJson()],
      };

  @override
  List<Object> get props => [
        wallet,
        sbCoins,
        holdings,
        orders,
        pendingReserved,
        realisedPnl,
        charges,
        transactions,
      ];
}