class Ledger {
  final String id;
  final String name;
  final String alias;
  final String groupName; // Parent group name, e.g. "Capital Account", "Current Assets"
  final double openingBalance;
  final bool isDebit; // True for Debit, False for Credit

  Ledger({
    required this.id,
    required this.name,
    this.alias = '',
    required this.groupName,
    this.openingBalance = 0.0,
    this.isDebit = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'alias': alias,
      'groupName': groupName,
      'openingBalance': openingBalance,
      'isDebit': isDebit,
    };
  }

  factory Ledger.fromJson(Map<String, dynamic> json) {
    return Ledger(
      id: json['id'],
      name: json['name'],
      alias: json['alias'] ?? '',
      groupName: json['groupName'],
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      isDebit: json['isDebit'] ?? true,
    );
  }
}

// Predefined account groups in Tally
class AccountGroups {
  static const String capitalAccount = 'Capital Account';
  static const String currentAssets = 'Current Assets';
  static const String currentLiabilities = 'Current Liabilities';
  static const String fixedAssets = 'Fixed Assets';
  static const String investments = 'Investments';
  static const String loansLiability = 'Loans (Liability)';
  static const String bankAccounts = 'Bank Accounts';
  static const String cashInHand = 'Cash-in-Hand';
  static const String salesAccounts = 'Sales Accounts';
  static const String purchaseAccounts = 'Purchase Accounts';
  static const String directExpenses = 'Direct Expenses';
  static const String indirectExpenses = 'Indirect Expenses';
  static const String directIncomes = 'Direct Incomes';
  static const String indirectIncomes = 'Indirect Incomes';
  static const String suspenseAccount = 'Suspense A/c';

  static const List<String> list = [
    capitalAccount,
    loansLiability,
    currentLiabilities,
    fixedAssets,
    investments,
    currentAssets,
    bankAccounts,
    cashInHand,
    salesAccounts,
    purchaseAccounts,
    directExpenses,
    indirectExpenses,
    directIncomes,
    indirectIncomes,
    suspenseAccount,
  ];

  // Helper to determine standard balance type (Assets & Expenses are Debit; Liabilities, Capital, Equity & Income are Credit)
  static bool isDefaultDebit(String group) {
    switch (group) {
      case currentAssets:
      case fixedAssets:
      case investments:
      case bankAccounts:
      case cashInHand:
      case purchaseAccounts:
      case directExpenses:
      case indirectExpenses:
        return true;
      default:
        return false;
    }
  }

  // Helper to determine if a group belongs to Assets, Liabilities, Income, or Expenses
  static String getCategory(String group) {
    switch (group) {
      case fixedAssets:
      case currentAssets:
      case bankAccounts:
      case cashInHand:
      case investments:
        return 'Asset';
      case capitalAccount:
      case loansLiability:
      case currentLiabilities:
        return 'Liability';
      case salesAccounts:
      case directIncomes:
      case indirectIncomes:
        return 'Income';
      case purchaseAccounts:
      case directExpenses:
      case indirectExpenses:
        return 'Expense';
      default:
        return 'Liability'; // default fallback
    }
  }
}
