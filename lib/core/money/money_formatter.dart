import 'package:smartbulls/core/money/basis_points.dart';
import 'package:smartbulls/core/money/money.dart';

abstract final class MoneyFormatter {
  static const String rupee = '₹';
  static const String minus = '−';

  static String format(Money money, {bool signed = false}) {
    final body = '$rupee${amount(money.abs())}';
    return _withSign(body, money.paise, signed: signed);
  }

  static String amount(Money money) {
    final abs = money.paise.abs();
    final rupees = groupDigits(abs ~/ 100);
    final paise = (abs % 100).toString().padLeft(2, '0');
    final body = '$rupees.$paise';
    return money.isNegative ? '$minus$body' : body;
  }

  static String percent(BasisPoints bps, {bool signed = true}) {
    final abs = bps.value.abs();
    final body = '${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}%';
    return _withSign(body, bps.value, signed: signed);
  }

  static String compact(Money money) {
    final paise = money.paise.abs();
    final String body;
    if (paise >= 1000000000) {
      body = '${_oneDecimal(paise, 1000000000)}Cr';
    } else if (paise >= 10000000) {
      body = '${_oneDecimal(paise, 10000000)}L';
    } else if (paise >= 100000) {
      body = '${_oneDecimal(paise, 100000)}k';
    } else {
      return amount(money);
    }
    return money.isNegative ? '$minus$body' : body;
  }

  static String groupDigits(int value) {
    final digits = value.abs().toString();
    final sign = value.isNegative ? minus : '';
    if (digits.length <= 3) return '$sign$digits';
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final groups = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      groups.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    return '$sign${groups.join(',')},$tail';
  }

  static String _oneDecimal(int value, int divisor) {
    final tenths = (value * 10 + divisor ~/ 2) ~/ divisor;
    return '${tenths ~/ 10}.${tenths % 10}';
  }

  static String _withSign(String body, int raw, {required bool signed}) {
    if (raw < 0) return '$minus$body';
    if (signed && raw > 0) return '+$body';
    return body;
  }
}
