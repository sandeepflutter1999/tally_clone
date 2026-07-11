enum VoucherType {
  contra,    // F4 (Bank to Cash, Cash to Bank, Bank to Bank)
  payment,   // F5 (Cash/Bank to Expenses or Liabilities)
  receipt,   // F6 (Incomes or Capital to Cash/Bank)
  journal,   // F7 (Adjustments, non-cash entries)
  sales,     // F8 (Sales entries)
  purchase,  // F9 (Purchase entries)
}

extension VoucherTypeExtension on VoucherType {
  String get name {
    switch (this) {
      case VoucherType.contra:
        return 'Contra';
      case VoucherType.payment:
        return 'Payment';
      case VoucherType.receipt:
        return 'Receipt';
      case VoucherType.journal:
        return 'Journal';
      case VoucherType.sales:
        return 'Sales';
      case VoucherType.purchase:
        return 'Purchase';
    }
  }

  String get shortCode {
    switch (this) {
      case VoucherType.contra:
        return 'F4';
      case VoucherType.payment:
        return 'F5';
      case VoucherType.receipt:
        return 'F6';
      case VoucherType.journal:
        return 'F7';
      case VoucherType.sales:
        return 'F8';
      case VoucherType.purchase:
        return 'F9';
    }
  }
}

class LedgerEntry {
  final String ledgerId;
  final double amount;
  final bool isDebit; // True = Dr, False = Cr

  LedgerEntry({
    required this.ledgerId,
    required this.amount,
    required this.isDebit,
  });

  Map<String, dynamic> toJson() {
    return {
      'ledgerId': ledgerId,
      'amount': amount,
      'isDebit': isDebit,
    };
  }

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      ledgerId: json['ledgerId'],
      amount: (json['amount'] as num).toDouble(),
      isDebit: json['isDebit'],
    );
  }
}

class Voucher {
  final String id;
  final String voucherNo;
  final DateTime date;
  final VoucherType type;
  final List<LedgerEntry> entries;
  final String narration;

  Voucher({
    required this.id,
    required this.voucherNo,
    required this.date,
    required this.type,
    required this.entries,
    required this.narration,
  });

  // Helper to check if double-entry balances (Sum Dr == Sum Cr)
  bool get isBalanced {
    double drTotal = 0.0;
    double crTotal = 0.0;
    for (var entry in entries) {
      if (entry.isDebit) {
        drTotal += entry.amount;
      } else {
        crTotal += entry.amount;
      }
    }
    // Handle floating-point precision comparisons
    return (drTotal - crTotal).abs() < 0.001;
  }

  double get totalAmount {
    double total = 0.0;
    for (var entry in entries) {
      if (entry.isDebit) {
        total += entry.amount;
      }
    }
    return total;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'voucherNo': voucherNo,
      'date': date.toIso8601String(),
      'type': type.index,
      'entries': entries.map((e) => e.toJson()).toList(),
      'narration': narration,
    };
  }

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      id: json['id'],
      voucherNo: json['voucherNo'],
      date: DateTime.parse(json['date']),
      type: VoucherType.values[json['type']],
      entries: (json['entries'] as List)
          .map((e) => LedgerEntry.fromJson(e))
          .toList(),
      narration: json['narration'] ?? '',
    );
  }
}
