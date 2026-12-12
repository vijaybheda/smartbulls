import 'dart:async';
import 'dart:convert';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/market/repositories/price_source.dart';
import 'package:smartbulls/shared/portfolio/models/holding.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/models/portfolio.dart';
import 'package:smartbulls/shared/portfolio/models/top_up_plan.dart';
import 'package:smartbulls/shared/portfolio/models/transaction.dart';
import 'package:uuid/uuid.dart';

class PortfolioOrderException implements Exception {
  PortfolioOrderException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Owns wallet, holdings, orders and persists via [SharedPreferences].
class PortfolioRepository {
  PortfolioRepository({
    required PriceSource prices,
    required SharedPreferences prefs,
    Uuid? uuid,
    DateTime Function()? clock,
  })  : _prices = prices,
        _prefs = prefs,
        _uuid = uuid ?? const Uuid(),
        _clock = clock ?? DateTime.now,
        _portfolio = BehaviorSubject.seeded(Portfolio.initial);

  static const String _storageKey = 'portfolio_v1';
  static final Money _tradeCharge = Money.fromRupees(20);

  final PriceSource _prices;
  final SharedPreferences _prefs;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final BehaviorSubject<Portfolio> _portfolio;
  Future<void> _lock = Future<void>.value();

  Stream<Portfolio> get stream => _portfolio.stream;

  Portfolio get current => _portfolio.value;

  Future<void> load() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _portfolio.add(Portfolio.fromJson(map));
    } on Object {
      _portfolio.add(Portfolio.initial);
    }
  }

  Future<void> save() => _synchronized(() async {
        final json = jsonEncode(current.toJson());
        await _prefs.setString(_storageKey, json);
      });

  Future<void> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required OrderProduct product,
    required int quantity,
    MarketSegment segment = MarketSegment.equity,
  }) =>
      _synchronized(() async {
        final before = current;
        final quote = _prices.quote(symbol);
        if (quantity <= 0) {
          throw PortfolioOrderException('Invalid quantity');
        }
        if (!_prices.isTradable(symbol)) {
          throw PortfolioOrderException('Symbol not tradable');
        }
        if (quote == null) {
          throw PortfolioOrderException('Market unavailable');
        }
        final ltp = quote.ltp;
        final cost = ltp.times(quantity) + _tradeCharge;
        if (side == OrderSide.buy && cost > before.availableBalance) {
          throw PortfolioOrderException('Insufficient virtual balance');
        }
        if (side == OrderSide.sell && quantity > before.heldQuantity(symbol)) {
          throw PortfolioOrderException('Insufficient holdings');
        }

        final after = side == OrderSide.buy
            ? _applyBuy(before, symbol, quantity, ltp, _tradeCharge)
            : _applySell(before, symbol, quantity, ltp, _tradeCharge);
        final order = _newOrder(
          symbol: symbol,
          side: side,
          type: OrderType.market,
          product: product,
          quantity: quantity,
          segment: segment,
          status: OrderStatus.executed,
          executedPrice: ltp,
        );
        final tx = _tradeTransaction(order, ltp);
        await _commit(
          after.copyWith(
            orders: _prependOrder(after, order),
            transactions: [tx, ...after.transactions],
          ),
        );
      });

  Future<void> placeLimitOrder({
    required String symbol,
    required OrderSide side,
    required OrderProduct product,
    required int quantity,
    required Money limitPrice,
    MarketSegment segment = MarketSegment.equity,
  }) =>
      _synchronized(() async {
        final before = current;
        if (quantity <= 0) {
          throw PortfolioOrderException('Invalid quantity');
        }
        if (!_prices.isTradable(symbol)) {
          throw PortfolioOrderException('Symbol not tradable');
        }
        if (side == OrderSide.sell && quantity > before.heldQuantity(symbol)) {
          throw PortfolioOrderException('Insufficient holdings');
        }

        final quote = _prices.quote(symbol);
        final reserve = side == OrderSide.buy
            ? limitPrice.times(quantity)
            : Money.zero;
        if (side == OrderSide.buy &&
            reserve + _tradeCharge > before.availableBalance) {
          throw PortfolioOrderException('Insufficient virtual balance');
        }

        if (quote != null && _shouldFillLimit(side, quote.ltp, limitPrice)) {
          final ltp = quote.ltp;
          final cost = ltp.times(quantity) + _tradeCharge;
          if (side == OrderSide.buy && cost > before.availableBalance) {
            throw PortfolioOrderException('Insufficient virtual balance');
          }
          final after = side == OrderSide.buy
              ? _applyBuy(before, symbol, quantity, ltp, _tradeCharge)
              : _applySell(before, symbol, quantity, ltp, _tradeCharge);
          final order = _newOrder(
            symbol: symbol,
            side: side,
            type: OrderType.limit,
            product: product,
            quantity: quantity,
            segment: segment,
            status: OrderStatus.executed,
            limitPrice: limitPrice,
            executedPrice: ltp,
          );
          final tx = _tradeTransaction(order, ltp);
          await _commit(
            after.copyWith(
              orders: _prependOrder(after, order),
              transactions: [tx, ...after.transactions],
            ),
          );
          return;
        }

        final order = _newOrder(
          symbol: symbol,
          side: side,
          type: OrderType.limit,
          product: product,
          quantity: quantity,
          segment: segment,
          status: OrderStatus.pending,
          limitPrice: limitPrice,
        );
        await _commit(
          before.copyWith(
            pendingReserved: before.pendingReserved + reserve,
            orders: _prependOrder(before, order),
          ),
        );
      });

  Future<void> cancelOrder(String orderId) => _synchronized(() async {
        final before = current;
        final index = before.orders.indexWhere((o) => o.id == orderId);
        if (index < 0) {
          throw PortfolioOrderException('Order not found');
        }
        final order = before.orders[index];
        if (order.status != OrderStatus.pending) {
          throw PortfolioOrderException('Only pending orders can be cancelled');
        }
        final quote = _prices.quote(order.symbol);
        final release = order.reservedMargin(quote?.ltp ?? Money.zero);
        final updated = order.copyWith(status: OrderStatus.cancelled);
        final orders = [...before.orders];
        orders[index] = updated;
        await _commit(
          before.copyWith(
            orders: orders,
            pendingReserved: before.pendingReserved - release,
          ),
        );
      });

  Future<void> squareOff(String symbol) => _synchronized(() async {
        final before = current;
        final qty = before.heldQuantity(symbol);
        if (qty <= 0) {
          throw PortfolioOrderException('No position to square off');
        }
        final quote = _prices.quote(symbol);
        if (quote == null) {
          throw PortfolioOrderException('Market unavailable');
        }
        final ltp = quote.ltp;
        final after = _applySell(before, symbol, qty, ltp, _tradeCharge);
        final order = _newOrder(
          symbol: symbol,
          side: OrderSide.sell,
          type: OrderType.market,
          product: OrderProduct.intraday,
          quantity: qty,
          segment: MarketSegment.equity,
          status: OrderStatus.executed,
          executedPrice: ltp,
        );
        final tx = _tradeTransaction(order, ltp);
        await _commit(
          after.copyWith(
            orders: _prependOrder(after, order),
            transactions: [tx, ...after.transactions],
          ),
        );
      });

  Future<void> applyTopUp(TopUpPlan plan) => _synchronized(() async {
        final before = current;
        final tx = Transaction(
          id: _uuid.v4(),
          type: TransactionType.topUp,
          title: plan.label,
          amount: plan.virtualCredit,
          createdAt: _clock(),
        );
        await _commit(
          before.copyWith(
            wallet: before.wallet + plan.virtualCredit,
            transactions: [tx, ...before.transactions],
          ),
        );
      });

  Future<void> creditReferralSb([int coins = 100]) => _synchronized(() async {
        final before = current;
        final tx = Transaction(
          id: _uuid.v4(),
          type: TransactionType.referral,
          title: 'Referral bonus',
          sbDelta: coins,
          createdAt: _clock(),
        );
        await _commit(
          before.copyWith(
            sbCoins: before.sbCoins + coins,
            transactions: [tx, ...before.transactions],
          ),
        );
      });

  Portfolio _applyBuy(
    Portfolio p,
    String symbol,
    int quantity,
    Money ltp,
    Money charge,
  ) {
    final cost = ltp.times(quantity);
    final existing = p.holdingFor(symbol);
    final holdings = existing == null
        ? [
            ...p.holdings,
            Holding(symbol: symbol, quantity: quantity, totalCost: cost),
          ]
        : [
            for (final h in p.holdings)
              if (h.symbol == symbol)
                h.copyWith(
                  quantity: h.quantity + quantity,
                  totalCost: h.totalCost + cost,
                )
              else
                h,
          ];
    return p.copyWith(
      wallet: p.wallet - cost - charge,
      holdings: holdings,
      charges: p.charges + charge,
    );
  }

  Portfolio _applySell(
    Portfolio p,
    String symbol,
    int quantity,
    Money ltp,
    Money charge,
  ) {
    final proceeds = ltp.times(quantity);
    final existing = p.holdingFor(symbol)!;
    final remaining = existing.quantity - quantity;
    final costRemoved = remaining == 0
        ? existing.totalCost
        : Money(
            (existing.totalCost.paise * quantity * 2 + existing.quantity) ~/
                (existing.quantity * 2),
          );
    final holdings = [
      for (final h in p.holdings)
        if (h.symbol != symbol)
          h
        else if (remaining > 0)
          h.copyWith(
            quantity: remaining,
            totalCost: h.totalCost - costRemoved,
          ),
    ];
    return p.copyWith(
      wallet: p.wallet + proceeds - charge,
      holdings: holdings,
      realisedPnl: p.realisedPnl + (proceeds - costRemoved),
      charges: p.charges + charge,
    );
  }

  Order _newOrder({
    required String symbol,
    required OrderSide side,
    required OrderType type,
    required OrderProduct product,
    required int quantity,
    required MarketSegment segment,
    required OrderStatus status,
    Money? limitPrice,
    Money? executedPrice,
  }) =>
      Order(
        id: _uuid.v4(),
        symbol: symbol,
        side: side,
        type: type,
        product: product,
        quantity: quantity,
        status: status,
        limitPrice: limitPrice,
        executedPrice: executedPrice,
        segment: segment,
        createdAt: _clock(),
      );

  Transaction _tradeTransaction(Order order, Money price) => Transaction(
        id: _uuid.v4(),
        type: TransactionType.trade,
        title:
            '${order.side.name.toUpperCase()} ${order.quantity} ${order.symbol}',
        amount: price.times(order.quantity),
        createdAt: _clock(),
      );

  List<Order> _prependOrder(Portfolio p, Order order) =>
      [order, ...p.orders].take(200).toList();

  bool _shouldFillLimit(OrderSide side, Money ltp, Money limit) =>
      side == OrderSide.buy ? ltp <= limit : ltp >= limit;

  Future<void> _commit(Portfolio next) async {
    _portfolio.add(next);
    final json = jsonEncode(next.toJson());
    await _prefs.setString(_storageKey, json);
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final result = _lock.then((_) => action());
    _lock = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<void> dispose() => _portfolio.close();
}