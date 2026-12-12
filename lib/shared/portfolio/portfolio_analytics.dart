import 'package:smartbulls/core/money/basis_points.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/quote.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/portfolio/models/holding.dart';
import 'package:smartbulls/shared/portfolio/models/order.dart';
import 'package:smartbulls/shared/portfolio/models/portfolio.dart';

typedef QuoteLookup = Quote? Function(String symbol);
typedef SegmentLookup = MarketSegment Function(String symbol);

/// Derived portfolio figures from holdings, orders, and live quotes.
abstract final class PortfolioAnalytics {
  static Money invested(Portfolio portfolio) {
    var sum = Money.zero;
    for (final h in portfolio.holdings) {
      sum = sum + h.totalCost;
    }
    return sum;
  }

  static Money unrealized(Portfolio portfolio, QuoteLookup quoteFor) {
    var sum = Money.zero;
    for (final h in portfolio.holdings) {
      sum = sum + holdingUnrealized(h, quoteFor(h.symbol));
    }
    return sum;
  }

  static Money holdingUnrealized(Holding holding, Quote? quote) {
    if (quote == null) return Money.zero;
    return quote.ltp.times(holding.quantity) - holding.totalCost;
  }

  static Money netPnl(Portfolio portfolio, QuoteLookup quoteFor) =>
      portfolio.realisedPnl + unrealized(portfolio, quoteFor);

  static BasisPoints roi(Portfolio portfolio, QuoteLookup quoteFor) =>
      BasisPoints.of(netPnl(portfolio, quoteFor), const Money(Portfolio.initialWalletPaise));

  static double roiProgress(BasisPoints roiBps) {
    final pct = roiBps.asPercent.abs();
    if (pct <= 0) return 0;
    if (pct >= 100) return 1;
    return pct / 100;
  }

  static List<Holding> holdingsForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
  ) =>
      [
        for (final h in portfolio.holdings)
          if (segmentFor(h.symbol) == segment) h,
      ];

  static List<Order> ordersForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
  ) =>
      [
        for (final o in portfolio.orders)
          if (o.segment == segment || segmentFor(o.symbol) == segment) o,
      ];

  static Money pendingForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
    QuoteLookup quoteFor,
  ) {
    var sum = Money.zero;
    for (final order in portfolio.orders) {
      if (order.status != OrderStatus.pending) continue;
      if (order.segment != segment && segmentFor(order.symbol) != segment) {
        continue;
      }
      final ltp = quoteFor(order.symbol)?.ltp ?? Money.zero;
      sum = sum + order.reservedMargin(ltp);
    }
    return sum;
  }

  static Money investedForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
  ) {
    var sum = Money.zero;
    for (final h in holdingsForSegment(portfolio, segment, segmentFor)) {
      sum = sum + h.totalCost;
    }
    return sum;
  }

  static Money unrealizedForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
    QuoteLookup quoteFor,
  ) {
    var sum = Money.zero;
    for (final h in holdingsForSegment(portfolio, segment, segmentFor)) {
      sum = sum + holdingUnrealized(h, quoteFor(h.symbol));
    }
    return sum;
  }

  static Money _share(Money part, Money whole, Money total) {
    if (whole.isZero || total.isZero) return Money.zero;
    return Money((total.paise * part.paise) ~/ whole.paise);
  }

  static Money realisedForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
  ) {
    final whole = invested(portfolio);
    final part = investedForSegment(portfolio, segment, segmentFor);
    return _share(part, whole, portfolio.realisedPnl);
  }

  static Money chargesForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
  ) {
    final whole = invested(portfolio);
    final part = investedForSegment(portfolio, segment, segmentFor);
    return _share(part, whole, portfolio.charges);
  }

  static Money netForSegment(
    Portfolio portfolio,
    MarketSegment segment,
    SegmentLookup segmentFor,
    QuoteLookup quoteFor,
  ) =>
      realisedForSegment(portfolio, segment, segmentFor) +
      unrealizedForSegment(portfolio, segment, segmentFor, quoteFor) -
      chargesForSegment(portfolio, segment, segmentFor);
}