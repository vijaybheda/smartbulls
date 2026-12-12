import 'package:smartbulls/shared/market/models/quote.dart';

/// Live price access for order execution and UI.
abstract interface class PriceSource {
  Quote? quote(String symbol);

  bool isTradable(String symbol);
}