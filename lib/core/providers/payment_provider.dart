import 'dart:math';
import 'package:flutter/foundation.dart';

enum PaymentMethod { cash, card, upi }

class PaymentRecord {
  PaymentRecord({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.method,
    required this.date,
    this.refunded = false,
  });

  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final PaymentMethod method;
  final DateTime date;
  final bool refunded;

  PaymentRecord copyWith({bool? refunded}) => PaymentRecord(
        id: id,
        memberId: memberId,
        memberName: memberName,
        amount: amount,
        method: method,
        date: date,
        refunded: refunded ?? this.refunded,
      );
}

class PaymentProvider extends ChangeNotifier {
  final List<PaymentRecord> _payments = <PaymentRecord>[
    PaymentRecord(
      id: 'p1',
      memberId: 'm1',
      memberName: 'Riya Sharma',
      amount: 1999.0,
      method: PaymentMethod.upi,
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    PaymentRecord(
      id: 'p2',
      memberId: 'm2',
      memberName: 'Arjun Mehta',
      amount: 2999.0,
      method: PaymentMethod.card,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  List<PaymentRecord> get payments => List<PaymentRecord>.unmodifiable(_payments);

  void addPayment({
    required String memberId,
    required String memberName,
    required double amount,
    required PaymentMethod method,
  }) {
    final String id = 'p${Random().nextInt(999999)}';
    _payments.insert(
      0,
      PaymentRecord(
        id: id,
        memberId: memberId,
        memberName: memberName,
        amount: amount,
        method: method,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void refund(String id) {
    final int idx = _payments.indexWhere((PaymentRecord p) => p.id == id);
    if (idx != -1 && !_payments[idx].refunded) {
      _payments[idx] = _payments[idx].copyWith(refunded: true);
      notifyListeners();
    }
  }

  Future<String> exportCsv() async {
    final StringBuffer b = StringBuffer('id,memberId,memberName,amount,method,date,refunded\n');
    for (final PaymentRecord p in _payments) {
      b.writeln('${p.id},${p.memberId},${p.memberName},${p.amount},${p.method.name},${p.date.toIso8601String()},${p.refunded}');
    }
    return b.toString();
  }
}


