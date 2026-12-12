import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';
import 'package:smartbulls/shared/market/models/segment.dart';

/// Static reference data for a tradable or display instrument.
class Instrument extends Equatable {
  const Instrument({
    required this.symbol,
    required this.name,
    required this.segment,
    required this.prevClose,
    required this.tickSize,
    this.expiry,
    this.isTradable = true,
    this.lotSize = 1,
    this.logoUrl,
  });

  factory Instrument.fromJson(Map<String, dynamic> json) {
    final segment = _parseSegment(json['segment'] as String?);
    final prevClose =
        Money.tryParse(json['prevClose'] as String) ?? Money.zero;
    final tickSize =
        Money.tryParse(json['tickSize'] as String) ?? Money.fromRupees(0.05);
    final expiryRaw = json['expiry'] as String?;
    return Instrument(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      segment: segment,
      prevClose: prevClose,
      tickSize: tickSize,
      expiry: expiryRaw == null ? null : DateTime.tryParse(expiryRaw),
      isTradable: json['isTradable'] as bool? ?? _defaultTradable(segment),
      lotSize: (json['lotSize'] as num?)?.toInt() ?? _defaultLotSize(segment),
      logoUrl: json['logoUrl'] as String?,
    );
  }

  final String symbol;
  final String name;
  final MarketSegment segment;
  final Money prevClose;
  final Money tickSize;
  final DateTime? expiry;
  final bool isTradable;
  final int lotSize;
  final String? logoUrl;

  /// Network logo when available; [InstrumentAvatar] falls back to monogram.
  String? get imageUrl {
    final explicit = logoUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    // Equity CDN logos are often hotlink-blocked (403); keep monogram unless
    // seed JSON provides an explicit logoUrl. Crypto icons are usually public.
    return switch (segment) {
      MarketSegment.equity => null,
      MarketSegment.crypto => _cryptoIconUrl(symbol),
      MarketSegment.fno => null,
    };
  }

  static String? _cryptoIconUrl(String symbol) {
    final base = symbol
        .toUpperCase()
        .replaceAll(RegExp(r'INR$'), '')
        .toLowerCase();
    if (base.isEmpty) return null;
    return 'https://assets.coincap.io/assets/icons/$base@2x.png';
  }

  String get monogram {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w.length > 1)
        .toList();
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return symbol.length >= 2
        ? symbol.substring(0, 2).toUpperCase()
        : symbol.toUpperCase();
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return symbol.toLowerCase().contains(q) || name.toLowerCase().contains(q);
  }

  static MarketSegment _parseSegment(String? raw) {
    return switch (raw?.toLowerCase()) {
      'equity' => MarketSegment.equity,
      'fno' || 'f&o' => MarketSegment.fno,
      'crypto' => MarketSegment.crypto,
      _ => MarketSegment.equity,
    };
  }

  static bool _defaultTradable(MarketSegment segment) => true;

  static int _defaultLotSize(MarketSegment segment) => switch (segment) {
        MarketSegment.fno => 25,
        _ => 1,
      };

  @override
  List<Object?> get props => [symbol];
}