import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';

enum TransactionType { topUp, referral, trade, redemption }

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    this.amount,
    this.sbDelta,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        type: TransactionType.values.byName(json['type'] as String),
        title: json['title'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        amount: json['amountPaise'] != null
            ? Money(json['amountPaise'] as int)
            : null,
        sbDelta: json['sbDelta'] as int?,
      );

  final String id;
  final TransactionType type;
  final String title;
  final Money? amount;
  final int? sbDelta;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        if (amount != null) 'amountPaise': amount!.paise,
        if (sbDelta != null) 'sbDelta': sbDelta,
      };

  @override
  List<Object?> get props => [id, type, createdAt];
}