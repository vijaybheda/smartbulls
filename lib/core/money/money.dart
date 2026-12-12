import 'package:equatable/equatable.dart';

/// Indian rupees as integer paise (₹1 = 100 paise).
class Money extends Equatable implements Comparable<Money> {
  const Money(this.paise);

  final int paise;

  static const Money zero = Money(0);

  static final RegExp _decimal = RegExp(r'^(\d{1,13})(?:\.(\d{1,2}))?$');

  static Money? tryParse(String raw) {
    final match = _decimal.firstMatch(raw.trim());
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return Money(rupees * 100 + int.parse(fraction));
  }

  factory Money.fromRupees(num rupees) =>
      Money((rupees * 100).round());

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator -(Money other) => Money(paise - other.paise);

  Money operator -() => Money(-paise);

  bool operator >(Money other) => paise > other.paise;

  bool operator <(Money other) => paise < other.paise;

  bool operator >=(Money other) => paise >= other.paise;

  bool operator <=(Money other) => paise <= other.paise;

  Money times(int quantity) => Money(paise * quantity);

  Money abs() => Money(paise.abs());

  bool get isNegative => paise < 0;

  bool get isPositive => paise > 0;

  bool get isZero => paise == 0;

  double get asRupees => paise / 100.0;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object> get props => [paise];
}
