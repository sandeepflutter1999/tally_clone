import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/company.dart';
import '../models/ledger.dart';
import '../models/voucher.dart';

class AccountingProvider extends ChangeNotifier {
  List<Company> _companies = [];
  Company? _activeCompany;
  List<Ledger> _ledgers = [];
  List<Voucher> _vouchers = [];

  List<Company> get companies => _companies;
  Company? get activeCompany => _activeCompany;
  List<Ledger> get ledgers => _ledgers;
  List<Voucher> get vouchers => _vouchers;

  AccountingProvider() {
    _loadInitialData();
  }

  // --- LOCAL PERSISTENCE ---

  Future<void> _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load companies
    final companiesJson = prefs.getString('raftar_companies');
    if (companiesJson != null) {
      try {
        final List decoded = jsonDecode(companiesJson);
        _companies = decoded.map((item) => Company.fromJson(item)).toList();
      } catch (e) {
        debugPrint("Error loading companies: $e");
      }
    }

    // Load active company ID
    final activeId = prefs.getString('raftar_active_company_id');
    if (activeId != null && _companies.any((c) => c.id == activeId)) {
      _activeCompany = _companies.firstWhere((c) => c.id == activeId);
      await _loadCompanyData(_activeCompany!.id);
    }
    
    notifyListeners();
  }

  Future<void> _saveCompanies() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_companies.map((c) => c.toJson()).toList());
    await prefs.setString('raftar_companies', jsonStr);
  }

  Future<void> _loadCompanyData(String companyId) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load Ledgers for active company
    final ledgersJson = prefs.getString('raftar_ledgers_$companyId');
    if (ledgersJson != null) {
      try {
        final List decoded = jsonDecode(ledgersJson);
        _ledgers = decoded.map((item) => Ledger.fromJson(item)).toList();
      } catch (e) {
        debugPrint("Error loading ledgers: $e");
        _setPredefinedLedgers();
      }
    } else {
      _setPredefinedLedgers();
    }

    // Load Vouchers for active company
    final vouchersJson = prefs.getString('raftar_vouchers_$companyId');
    if (vouchersJson != null) {
      try {
        final List decoded = jsonDecode(vouchersJson);
        _vouchers = decoded.map((item) => Voucher.fromJson(item)).toList();
      } catch (e) {
        debugPrint("Error loading vouchers: $e");
        _vouchers = [];
      }
    } else {
      _vouchers = [];
    }
  }

  Future<void> _saveCompanyData() async {
    if (_activeCompany == null) return;
    final companyId = _activeCompany!.id;
    final prefs = await SharedPreferences.getInstance();

    final ledgersJson = jsonEncode(_ledgers.map((l) => l.toJson()).toList());
    await prefs.setString('raftar_ledgers_$companyId', ledgersJson);

    final vouchersJson = jsonEncode(_vouchers.map((v) => v.toJson()).toList());
    await prefs.setString('raftar_vouchers_$companyId', vouchersJson);
  }

  void _setPredefinedLedgers() {
    // Tally by default has Cash and Profit & Loss A/c
    _ledgers = [
      Ledger(
        id: 'ledger_cash',
        name: 'Cash',
        groupName: AccountGroups.cashInHand,
        openingBalance: 0.0,
        isDebit: true,
      ),
      Ledger(
        id: 'ledger_pl',
        name: 'Profit & Loss A/c',
        groupName: AccountGroups.suspenseAccount,
        openingBalance: 0.0,
        isDebit: false,
      ),
    ];
  }

  // --- COMPANY MANAGEMENT ---

  Future<void> createCompany(Company company) async {
    _companies.add(company);
    await _saveCompanies();
    await selectCompany(company);
    notifyListeners();
  }

  Future<void> selectCompany(Company company) async {
    _activeCompany = company;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('raftar_active_company_id', company.id);
    await _loadCompanyData(company.id);
    notifyListeners();
  }

  Future<void> deleteCompany(String companyId) async {
    _companies.removeWhere((c) => c.id == companyId);
    await _saveCompanies();
    if (_activeCompany?.id == companyId) {
      _activeCompany = null;
      _ledgers = [];
      _vouchers = [];
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('raftar_active_company_id');
    }
    notifyListeners();
  }

  Future<void> shutCompany() async {
    _activeCompany = null;
    _ledgers = [];
    _vouchers = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('raftar_active_company_id');
    notifyListeners();
  }

  // --- LEDGER MANAGEMENT ---

  Future<void> createLedger(Ledger ledger) async {
    _ledgers.add(ledger);
    await _saveCompanyData();
    notifyListeners();
  }

  Future<void> updateLedger(Ledger updatedLedger) async {
    final index = _ledgers.indexWhere((l) => l.id == updatedLedger.id);
    if (index != -1) {
      _ledgers[index] = updatedLedger;
      await _saveCompanyData();
      notifyListeners();
    }
  }

  Future<void> deleteLedger(String ledgerId) async {
    // Do not allow deleting Cash or Profit & Loss A/c
    if (ledgerId == 'ledger_cash' || ledgerId == 'ledger_pl') return;

    _ledgers.removeWhere((l) => l.id == ledgerId);
    // Remove ledger entries associated with this ledger? 
    // In Tally, you cannot delete a ledger if it contains transactions.
    // For simplicity, we just filter it out or remove it.
    await _saveCompanyData();
    notifyListeners();
  }

  // --- VOUCHER MANAGEMENT ---

  Future<void> addVoucher(Voucher voucher) async {
    _vouchers.add(voucher);
    await _saveCompanyData();
    notifyListeners();
  }

  Future<void> deleteVoucher(String voucherId) async {
    _vouchers.removeWhere((v) => v.id == voucherId);
    await _saveCompanyData();
    notifyListeners();
  }

  String getNextVoucherNo(VoucherType type) {
    final count = _vouchers.where((v) => v.type == type).length;
    return (count + 1).toString();
  }

  // --- ACCOUNTING ENGINE CALCULATIONS ---

  // Calculates running balance for a ledger
  double getLedgerNetBalance(String ledgerId) {
    final ledger = _ledgers.firstWhere((l) => l.id == ledgerId, orElse: () => Ledger(id: '', name: '', groupName: ''));
    if (ledger.id.isEmpty) return 0.0;

    double drTotal = ledger.isDebit ? ledger.openingBalance : 0.0;
    double crTotal = !ledger.isDebit ? ledger.openingBalance : 0.0;

    for (var voucher in _vouchers) {
      for (var entry in voucher.entries) {
        if (entry.ledgerId == ledgerId) {
          if (entry.isDebit) {
            drTotal += entry.amount;
          } else {
            crTotal += entry.amount;
          }
        }
      }
    }

    // Return Net balance from Group perspective
    final isDebitGroup = AccountGroups.isDefaultDebit(ledger.groupName);
    if (isDebitGroup) {
      return drTotal - crTotal; // positive represents Dr, negative represents Cr
    } else {
      return crTotal - drTotal; // positive represents Cr, negative represents Dr
    }
  }

  // Raw debit and credit totals
  Map<String, double> getLedgerDebitCreditTotals(String ledgerId) {
    final ledger = _ledgers.firstWhere((l) => l.id == ledgerId, orElse: () => Ledger(id: '', name: '', groupName: ''));
    if (ledger.id.isEmpty) return {'dr': 0.0, 'cr': 0.0};

    double drTotal = ledger.isDebit ? ledger.openingBalance : 0.0;
    double crTotal = !ledger.isDebit ? ledger.openingBalance : 0.0;

    for (var voucher in _vouchers) {
      for (var entry in voucher.entries) {
        if (entry.ledgerId == ledgerId) {
          if (entry.isDebit) {
            drTotal += entry.amount;
          } else {
            crTotal += entry.amount;
          }
        }
      }
    }

    return {'dr': drTotal, 'cr': crTotal};
  }

  // Dynamic Trial Balance Calculation
  // Returns a list of rows containing: ledger name, group name, debit total, credit total
  List<TrialBalanceRow> getTrialBalance() {
    List<TrialBalanceRow> rows = [];
    double totalDr = 0.0;
    double totalCr = 0.0;

    // Calculate P&L net income dynamically to check balance if needed
    final netPl = getNetProfit();

    for (var ledger in _ledgers) {
      if (ledger.id == 'ledger_pl') continue; // Dynamically added/calculated below

      final totals = getLedgerDebitCreditTotals(ledger.id);
      final dr = totals['dr']!;
      final cr = totals['cr']!;

      if (dr == 0 && cr == 0) continue;

      rows.add(TrialBalanceRow(
        ledgerId: ledger.id,
        ledgerName: ledger.name,
        groupName: ledger.groupName,
        debit: dr,
        credit: cr,
      ));

      totalDr += dr;
      totalCr += cr;
    }

    // Add Net Profit/Loss if non-zero
    if (netPl != 0) {
      if (netPl > 0) {
        // Net profit is Credit balance
        rows.add(TrialBalanceRow(
          ledgerId: 'ledger_pl',
          ledgerName: 'Profit & Loss A/c (Net Profit)',
          groupName: AccountGroups.suspenseAccount,
          debit: 0.0,
          credit: netPl,
        ));
        totalCr += netPl;
      } else {
        // Net loss is Debit balance
        rows.add(TrialBalanceRow(
          ledgerId: 'ledger_pl',
          ledgerName: 'Profit & Loss A/c (Net Loss)',
          groupName: AccountGroups.suspenseAccount,
          debit: netPl.abs(),
          credit: 0.0,
        ));
        totalDr += netPl.abs();
      }
    }

    return rows;
  }

  // Dynamic P&L Calculation
  double getNetProfit() {
    final plData = getProfitAndLoss();
    return plData.netProfit;
  }

  ProfitAndLossReport getProfitAndLoss() {
    double sales = 0.0;
    double directIncomes = 0.0;
    double purchase = 0.0;
    double directExpenses = 0.0;
    double indirectIncomes = 0.0;
    double indirectExpenses = 0.0;

    List<ReportLineItem> revenueItems = [];
    List<ReportLineItem> purchaseItems = [];
    List<ReportLineItem> directExpItems = [];
    List<ReportLineItem> indirectExpItems = [];
    List<ReportLineItem> indirectIncItems = [];

    for (var ledger in _ledgers) {
      if (ledger.id == 'ledger_pl') continue;
      final totals = getLedgerDebitCreditTotals(ledger.id);
      final net = totals['dr']! - totals['cr']!; // positive is Dr, negative is Cr

      if (totals['dr'] == 0 && totals['cr'] == 0) continue;

      if (ledger.groupName == AccountGroups.salesAccounts) {
        final val = -net; // Credits - Debits
        sales += val;
        revenueItems.add(ReportLineItem(name: ledger.name, amount: val));
      } else if (ledger.groupName == AccountGroups.directIncomes) {
        final val = -net;
        directIncomes += val;
        revenueItems.add(ReportLineItem(name: ledger.name, amount: val));
      } else if (ledger.groupName == AccountGroups.purchaseAccounts) {
        final val = net; // Debits - Credits
        purchase += val;
        purchaseItems.add(ReportLineItem(name: ledger.name, amount: val));
      } else if (ledger.groupName == AccountGroups.directExpenses) {
        final val = net;
        directExpenses += val;
        directExpItems.add(ReportLineItem(name: ledger.name, amount: val));
      } else if (ledger.groupName == AccountGroups.indirectExpenses) {
        final val = net;
        indirectExpenses += val;
        indirectExpItems.add(ReportLineItem(name: ledger.name, amount: val));
      } else if (ledger.groupName == AccountGroups.indirectIncomes) {
        final val = -net;
        indirectIncomes += val;
        indirectIncItems.add(ReportLineItem(name: ledger.name, amount: val));
      }
    }

    final grossProfit = sales + directIncomes - purchase - directExpenses;
    final netProfit = grossProfit + indirectIncomes - indirectExpenses;

    return ProfitAndLossReport(
      sales: sales,
      directIncomes: directIncomes,
      purchase: purchase,
      directExpenses: directExpenses,
      indirectIncomes: indirectIncomes,
      indirectExpenses: indirectExpenses,
      grossProfit: grossProfit,
      netProfit: netProfit,
      revenueItems: revenueItems,
      purchaseItems: purchaseItems,
      directExpItems: directExpItems,
      indirectExpItems: indirectExpItems,
      indirectIncItems: indirectIncItems,
    );
  }

  // Dynamic Balance Sheet Calculation
  BalanceSheetReport getBalanceSheet() {
    double capital = 0.0;
    double loans = 0.0;
    double currentLiabilities = 0.0;

    double fixedAssets = 0.0;
    double investments = 0.0;
    double currentAssets = 0.0;
    double bankAccounts = 0.0;
    double cashInHand = 0.0;

    List<ReportLineItem> capitalItems = [];
    List<ReportLineItem> loansItems = [];
    List<ReportLineItem> currLiabItems = [];

    List<ReportLineItem> fixedAssetItems = [];
    List<ReportLineItem> investmentItems = [];
    List<ReportLineItem> currAssetItems = [];

    for (var ledger in _ledgers) {
      if (ledger.id == 'ledger_pl') continue;
      final totals = getLedgerDebitCreditTotals(ledger.id);
      final net = totals['dr']! - totals['cr']!; // Positive Dr, Negative Cr

      if (totals['dr'] == 0 && totals['cr'] == 0) continue;

      final category = AccountGroups.getCategory(ledger.groupName);

      if (category == 'Liability') {
        final val = -net; // Credit Balance
        if (ledger.groupName == AccountGroups.capitalAccount) {
          capital += val;
          capitalItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else if (ledger.groupName == AccountGroups.loansLiability) {
          loans += val;
          loansItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else {
          currentLiabilities += val;
          currLiabItems.add(ReportLineItem(name: ledger.name, amount: val));
        }
      } else if (category == 'Asset') {
        final val = net; // Debit Balance
        if (ledger.groupName == AccountGroups.fixedAssets) {
          fixedAssets += val;
          fixedAssetItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else if (ledger.groupName == AccountGroups.investments) {
          investments += val;
          investmentItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else if (ledger.groupName == AccountGroups.bankAccounts) {
          bankAccounts += val;
          fixedAssetItems.add(ReportLineItem(name: ledger.name, amount: val)); // Group with assets or show separately
          currentAssets += val; // Include bank/cash in current assets for report
          currAssetItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else if (ledger.groupName == AccountGroups.cashInHand) {
          cashInHand += val;
          currentAssets += val;
          currAssetItems.add(ReportLineItem(name: ledger.name, amount: val));
        } else {
          currentAssets += val;
          currAssetItems.add(ReportLineItem(name: ledger.name, amount: val));
        }
      }
    }

    final netProfit = getNetProfit();

    // Sum Assets
    final totalAssets = fixedAssets + investments + currentAssets;
    // Sum Liabilities + Capital + Profit
    final totalLiabilities = capital + loans + currentLiabilities + netProfit;

    return BalanceSheetReport(
      capitalAccount: capital,
      loansLiability: loans,
      currentLiabilities: currentLiabilities,
      netProfit: netProfit,
      fixedAssets: fixedAssets,
      investments: investments,
      currentAssets: currentAssets,
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
      capitalItems: capitalItems,
      loansItems: loansItems,
      currLiabItems: currLiabItems,
      fixedAssetItems: fixedAssetItems,
      investmentItems: investmentItems,
      currAssetItems: currAssetItems,
    );
  }

  // Get transactions for a ledger
  List<LedgerTransaction> getLedgerBook(String ledgerId) {
    final ledger = _ledgers.firstWhere((l) => l.id == ledgerId);
    double runningBalance = ledger.openingBalance;
    bool currentIsDebit = ledger.isDebit;

    List<LedgerTransaction> txs = [];

    // Add opening balance
    if (ledger.openingBalance > 0) {
      txs.add(LedgerTransaction(
        date: _activeCompany?.financialYearFrom ?? DateTime.now(),
        particulars: 'Opening Balance',
        voucherType: 'Opening',
        voucherNo: '',
        debit: ledger.isDebit ? ledger.openingBalance : 0.0,
        credit: !ledger.isDebit ? ledger.openingBalance : 0.0,
        balance: runningBalance,
        isDebitBalance: currentIsDebit,
      ));
    }

    // Sort vouchers by date
    final sortedVouchers = List<Voucher>.from(_vouchers)..sort((a, b) => a.date.compareTo(b.date));

    for (var voucher in sortedVouchers) {
      for (var entry in voucher.entries) {
        if (entry.ledgerId == ledgerId) {
          // Find opposing ledgers (for particulars column)
          final opposition = voucher.entries
              .where((e) => e.ledgerId != ledgerId)
              .map((e) => _ledgers.firstWhere((l) => l.id == e.ledgerId, orElse: () => Ledger(id: '', name: 'Unknown', groupName: '')).name)
              .join(', ');

          final particulars = opposition.isNotEmpty ? opposition : 'Self';

          // Update running balance based on ledger type
          if (entry.isDebit) {
            if (currentIsDebit) {
              runningBalance += entry.amount;
            } else {
              runningBalance -= entry.amount;
              if (runningBalance < 0) {
                runningBalance = -runningBalance;
                currentIsDebit = true;
              }
            }
          } else {
            if (!currentIsDebit) {
              runningBalance += entry.amount;
            } else {
              runningBalance -= entry.amount;
              if (runningBalance < 0) {
                runningBalance = -runningBalance;
                currentIsDebit = false;
              }
            }
          }

          txs.add(LedgerTransaction(
            date: voucher.date,
            particulars: particulars,
            voucherType: voucher.type.name,
            voucherNo: voucher.voucherNo,
            debit: entry.isDebit ? entry.amount : 0.0,
            credit: !entry.isDebit ? entry.amount : 0.0,
            balance: runningBalance,
            isDebitBalance: currentIsDebit,
          ));
        }
      }
    }

    return txs;
  }
}

// Helper Report Data Structures

class TrialBalanceRow {
  final String ledgerId;
  final String ledgerName;
  final String groupName;
  final double debit;
  final double credit;

  TrialBalanceRow({
    required this.ledgerId,
    required this.ledgerName,
    required this.groupName,
    required this.debit,
    required this.credit,
  });
}

class ReportLineItem {
  final String name;
  final double amount;

  ReportLineItem({required this.name, required this.amount});
}

class ProfitAndLossReport {
  final double sales;
  final double directIncomes;
  final double purchase;
  final double directExpenses;
  final double indirectIncomes;
  final double indirectExpenses;
  final double grossProfit;
  final double netProfit;

  final List<ReportLineItem> revenueItems;
  final List<ReportLineItem> purchaseItems;
  final List<ReportLineItem> directExpItems;
  final List<ReportLineItem> indirectExpItems;
  final List<ReportLineItem> indirectIncItems;

  ProfitAndLossReport({
    required this.sales,
    required this.directIncomes,
    required this.purchase,
    required this.directExpenses,
    required this.indirectIncomes,
    required this.indirectExpenses,
    required this.grossProfit,
    required this.netProfit,
    required this.revenueItems,
    required this.purchaseItems,
    required this.directExpItems,
    required this.indirectExpItems,
    required this.indirectIncItems,
  });
}

class BalanceSheetReport {
  final double capitalAccount;
  final double loansLiability;
  final double currentLiabilities;
  final double netProfit;

  final double fixedAssets;
  final double investments;
  final double currentAssets;

  final double totalAssets;
  final double totalLiabilities;

  final List<ReportLineItem> capitalItems;
  final List<ReportLineItem> loansItems;
  final List<ReportLineItem> currLiabItems;
  final List<ReportLineItem> fixedAssetItems;
  final List<ReportLineItem> investmentItems;
  final List<ReportLineItem> currAssetItems;

  BalanceSheetReport({
    required this.capitalAccount,
    required this.loansLiability,
    required this.currentLiabilities,
    required this.netProfit,
    required this.fixedAssets,
    required this.investments,
    required this.currentAssets,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.capitalItems,
    required this.loansItems,
    required this.currLiabItems,
    required this.fixedAssetItems,
    required this.investmentItems,
    required this.currAssetItems,
  });
}

class LedgerTransaction {
  final DateTime date;
  final String particulars;
  final String voucherType;
  final String voucherNo;
  final double debit;
  final double credit;
  final double balance;
  final bool isDebitBalance;

  LedgerTransaction({
    required this.date,
    required this.particulars,
    required this.voucherType,
    required this.voucherNo,
    required this.debit,
    required this.credit,
    required this.balance,
    required this.isDebitBalance,
  });
}
