import 'package:equatable/equatable.dart';
import 'package:smartbulls/core/money/money.dart';

/// Simulated top-up: pay real-ish amount, receive virtual balance.
class TopUpPlan extends Equatable {
  const TopUpPlan({
    required this.id,
    required this.payAmount,
    required this.virtualCredit,
    required this.label,
  });

  final String id;
  final Money payAmount;
  final Money virtualCredit;
  final String label;

  static final starter = TopUpPlan(
    id: 'plan_10',
    payAmount: Money.fromRupees(10),
    virtualCredit: Money.fromRupees(100000),
    label: '₹10 → ₹1L virtual',
  );

  static final growth = TopUpPlan(
    id: 'plan_20',
    payAmount: Money.fromRupees(20),
    virtualCredit: Money.fromRupees(200000),
    label: '₹20 → ₹2L virtual',
  );

  static final pro = TopUpPlan(
    id: 'plan_50',
    payAmount: Money.fromRupees(50),
    virtualCredit: Money.fromRupees(750000),
    label: '₹50 → ₹7.5L virtual',
  );

  static final elite = TopUpPlan(
    id: 'plan_100',
    payAmount: Money.fromRupees(100),
    virtualCredit: Money.fromRupees(2000000),
    label: '₹100 → ₹20L virtual',
  );

  static final whale = TopUpPlan(
    id: 'plan_300',
    payAmount: Money.fromRupees(300),
    virtualCredit: Money.fromRupees(10000000),
    label: '₹300 → ₹1Cr virtual',
  );

  static final List<TopUpPlan> all = [starter, growth, pro, elite, whale];

  static TopUpPlan? byId(String id) {
    for (final plan in all) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  @override
  List<Object> get props => [id];
}