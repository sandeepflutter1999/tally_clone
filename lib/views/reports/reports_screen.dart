import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/language_provider.dart';
import '../../themes/app_theme.dart';
import '../../models/ledger.dart';
import '../../models/voucher.dart';
import '../../widgets/three_d_container.dart';

class ReportsScreen extends StatefulWidget {
  final int initialTab;
  const ReportsScreen({super.key, this.initialTab = 0});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedLedgerId; // for Ledger Book drill down

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: widget.initialTab);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AccountingProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final isRetro = themeProvider.isRetroTheme;

    // Prefill selected ledger id for ledger book if empty
    if (_selectedLedgerId == null && provider.ledgers.isNotEmpty) {
      _selectedLedgerId = provider.ledgers.first.id;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeProvider.bgSecondary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: themeProvider.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isRetro ? 'STATEMENTS & REPORTS' : lang.translate('reports'),
          style: TextStyle(
            color: themeProvider.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: isMobile ? 15 : 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: themeProvider.accentColor,
          labelColor: themeProvider.accentColor,
          unselectedLabelColor: themeProvider.textSecondary,
          isScrollable: isMobile, // scrollable on mobile to prevent squeezing tabs
          labelStyle: TextStyle(
            fontFamily: isRetro ? 'Courier' : null,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          tabs: [
            Tab(text: lang.translate('trial_balance')),
            Tab(text: lang.translate('balance_sheet')),
            Tab(text: lang.translate('profit_loss')),
            Tab(text: lang.translate('day_book')),
            Tab(text: lang.translate('ledger_book')),
          ],
        ),
      ),
      body: Container(
        color: themeProvider.bgPrimary,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildTrialBalanceTab(provider, themeProvider, lang, isMobile),
            _buildBalanceSheetTab(provider, themeProvider, lang, isMobile),
            _buildProfitLossTab(provider, themeProvider, lang, isMobile),
            _buildDayBookTab(provider, themeProvider, lang, isMobile),
            _buildLedgerBookTab(provider, themeProvider, lang, isMobile),
          ],
        ),
      ),
    );
  }

  // --- TRIAL BALANCE ---
  Widget _buildTrialBalanceTab(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';
    final rows = provider.getTrialBalance();

    double totalDr = 0.0;
    double totalCr = 0.0;
    for (var r in rows) {
      totalDr += r.debit;
      totalCr += r.credit;
    }

    if (rows.isEmpty) {
      return _buildEmptyState(themeProvider, 'No transactions found. Trial Balance is empty.');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: ThreeDContainer(
        isRetro: isRetro,
        borderRadius: 12,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: isMobile ? 600 : MediaQuery.of(context).size.width - 48,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  color: themeProvider.bgSecondary,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(lang.translate('particulars'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(lang.translate('under_group'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text('${lang.translate('debit_label')} ($currency)', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text('${lang.translate('credit_label')} ($currency)', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final r = rows[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: themeProvider.borderPrimary.withOpacity(0.15), width: 0.5)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              r.ledgerName,
                              style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              r.groupName,
                              style: TextStyle(color: themeProvider.textSecondary, fontSize: 11),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                r.debit > 0 ? r.debit.toStringAsFixed(2) : '',
                                style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                r.credit > 0 ? r.credit.toStringAsFixed(2) : '',
                                style: TextStyle(color: themeProvider.warningColor, fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  color: themeProvider.bgSecondary,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          'Grand Total:',
                          style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            totalDr.toStringAsFixed(2),
                            style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            totalCr.toStringAsFixed(2),
                            style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- BALANCE SHEET ---
  Widget _buildBalanceSheetTab(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';
    final report = provider.getBalanceSheet();

    final liabilitiesWidget = ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: themeProvider.bgSecondary,
            child: Text(
              isRetro ? 'LIABILITIES / CAPITAL' : 'Liabilities & Capital',
              style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          _buildReportSectionHeader(themeProvider, 'Capital Account', report.capitalAccount, currency),
          ...report.capitalItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Loans (Liability)', report.loansLiability, currency),
          ...report.loansItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Current Liabilities', report.currentLiabilities, currency),
          ...report.currLiabItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),

          const Divider(height: 20, thickness: 1),
          _buildReportSectionHeader(
            themeProvider,
            report.netProfit >= 0 ? 'Profit & Loss A/c (Net Profit)' : 'Profit & Loss A/c (Net Loss)',
            report.netProfit,
            currency,
            highlight: true,
          ),
          
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            color: themeProvider.bgSecondary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Liabilities:', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                Text('$currency${report.totalLiabilities.toStringAsFixed(2)}', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );

    final assetsWidget = ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: themeProvider.bgSecondary,
            child: Text(
              'ASSETS',
              style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          _buildReportSectionHeader(themeProvider, 'Fixed Assets', report.fixedAssets, currency),
          ...report.fixedAssetItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Investments', report.investments, currency),
          ...report.investmentItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Current Assets', report.currentAssets, currency),
          ...report.currAssetItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          const SizedBox(height: 50),
          Container(
            padding: const EdgeInsets.all(12),
            color: themeProvider.bgSecondary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Assets:', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                Text('$currency${report.totalAssets.toStringAsFixed(2)}', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );

    return isMobile
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                liabilitiesWidget,
                const SizedBox(height: 16),
                assetsWidget,
              ],
            ),
          )
        : Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 16, top: 16, bottom: 16, right: 8),
                  child: liabilitiesWidget,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 8, top: 16, bottom: 16, right: 16),
                  child: assetsWidget,
                ),
              ),
            ],
          );
  }

  // --- PROFIT AND LOSS ACCOUNT ---
  Widget _buildProfitLossTab(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';
    final report = provider.getProfitAndLoss();

    final debitsWidget = ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: themeProvider.bgSecondary,
            child: Text('DEBITS / EXPENSES', style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          _buildReportSectionHeader(themeProvider, 'Purchase Accounts', report.purchase, currency),
          ...report.purchaseItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Direct Expenses', report.directExpenses, currency),
          ...report.directExpItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),

          _buildReportSectionHeader(themeProvider, 'Indirect Expenses', report.indirectExpenses, currency),
          ...report.indirectExpItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          if (report.netProfit >= 0) ...[
            const Divider(height: 20),
            _buildReportSectionHeader(themeProvider, 'Net Profit (Transfer to Balance Sheet)', report.netProfit, currency, highlight: true),
          ],
          
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(12),
            color: themeProvider.bgSecondary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Debit:', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  '$currency${(report.purchase + report.directExpenses + report.indirectExpenses + (report.netProfit >= 0 ? report.netProfit : 0)).toStringAsFixed(2)}',
                  style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final creditsWidget = ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: themeProvider.bgSecondary,
            child: Text('CREDITS / INCOMES', style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          _buildReportSectionHeader(themeProvider, 'Sales Accounts', report.sales, currency),
          ...report.revenueItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),
          
          _buildReportSectionHeader(themeProvider, 'Direct Incomes', report.directIncomes, currency),
          
          _buildReportSectionHeader(themeProvider, 'Indirect Incomes', report.indirectIncomes, currency),
          ...report.indirectIncItems.map((item) => _buildReportLineDetail(themeProvider, item, currency)),

          if (report.netProfit < 0) ...[
            const Divider(height: 20),
            _buildReportSectionHeader(themeProvider, 'Net Loss', report.netProfit.abs(), currency, highlight: true),
          ],

          const SizedBox(height: 50),
          Container(
            padding: const EdgeInsets.all(12),
            color: themeProvider.bgSecondary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Credit:', style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  '$currency${(report.sales + report.directIncomes + report.indirectIncomes + (report.netProfit < 0 ? report.netProfit.abs() : 0)).toStringAsFixed(2)}',
                  style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return isMobile
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                debitsWidget,
                const SizedBox(height: 16),
                creditsWidget,
              ],
            ),
          )
        : Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 16, top: 16, bottom: 16, right: 8),
                  child: debitsWidget,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 8, top: 16, bottom: 16, right: 16),
                  child: creditsWidget,
                ),
              ),
            ],
          );
  }

  // --- DAY BOOK ---
  Widget _buildDayBookTab(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';
    final vouchers = provider.vouchers;

    if (vouchers.isEmpty) {
      return _buildEmptyState(themeProvider, 'No transactions found. Day Book is empty.');
    }

    final reversedVouchers = List<Voucher>.from(vouchers)..sort((a, b) => b.date.compareTo(a.date));

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: reversedVouchers.length,
      itemBuilder: (context, index) {
        final vch = reversedVouchers[index];
        final formattedDate = DateFormat('dd-MMM-yyyy').format(vch.date);

        return ThreeDContainer(
          isRetro: isRetro,
          margin: const EdgeInsets.only(bottom: 10),
          borderRadius: 10,
          child: ExpansionTile(
            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            iconColor: themeProvider.accentColor,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ThreeDContainer(
                      isRetro: isRetro,
                      borderRadius: 4,
                      surfaceColor: themeProvider.highlightBg.withOpacity(0.3),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        child: Text(
                          vch.type.name,
                          style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'No. ${vch.voucherNo}',
                      style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
                Text(
                  '$currency${vch.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            subtitle: Text(
              'Date: $formattedDate | ${lang.translate('narration_label')} ${vch.narration.isNotEmpty ? vch.narration : "None"}',
              style: TextStyle(color: themeProvider.textSecondary, fontSize: 11),
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                color: themeProvider.bgSecondary.withOpacity(0.4),
                child: Column(
                  children: [
                    ...vch.entries.map((entry) {
                      final ledgerName = provider.ledgers.firstWhere((l) => l.id == entry.ledgerId, orElse: () => Ledger(id: '', name: 'Unknown', groupName: '')).name;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.0),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 35,
                              child: Text(
                                entry.isDebit ? 'Dr' : 'Cr',
                                style: TextStyle(
                                  color: entry.isDebit ? themeProvider.accentColor : themeProvider.warningColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                ledgerName,
                                style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                              ),
                            ),
                            Text(
                              '$currency${entry.amount.toStringAsFixed(2)}',
                              style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ThreeDContainer(
                          isRetro: isRetro,
                          isClickable: true,
                          borderDark: themeProvider.warningColor,
                          borderLight: themeProvider.warningColor.withOpacity(0.4),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: themeProvider.bgSurface,
                                title: const Text('Delete Voucher?'),
                                content: Text('Are you sure you want to delete Voucher No. ${vch.voucherNo}? This action is irreversible.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: Text(lang.translate('cancel'), style: TextStyle(color: themeProvider.textSecondary)),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteVoucher(vch.id);
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Voucher deleted successfully.')),
                                      );
                                    },
                                    child: Text(lang.translate('delete'), style: TextStyle(color: themeProvider.warningColor)),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            child: Icon(Icons.delete_forever, color: Colors.red, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- LEDGER BOOK ---
  Widget _buildLedgerBookTab(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';
    final ledgers = provider.ledgers;

    if (_selectedLedgerId == null || !ledgers.any((l) => l.id == _selectedLedgerId)) {
      return _buildEmptyState(themeProvider, 'Please configure ledgers first.');
    }

    final txs = provider.getLedgerBook(_selectedLedgerId!);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Select Ledger: ',
                style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 8),
              ThreeDContainer(
                isRetro: isRetro,
                borderRadius: 6,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedLedgerId,
                    dropdownColor: themeProvider.bgSurface,
                    style: TextStyle(color: themeProvider.textPrimary, fontSize: 12, fontFamily: isRetro ? 'Courier' : null),
                    items: ledgers.map((l) {
                      return DropdownMenuItem(
                        value: l.id,
                        child: Text(l.name, style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedLedgerId = val;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ThreeDContainer(
              isRetro: isRetro,
              borderRadius: 12,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 600, // Fixed width scrolling container to prevent squishing
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        color: themeProvider.bgSecondary,
                        child: Row(
                          children: [
                            SizedBox(width: 80, child: Text('Date', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11))),
                            Expanded(flex: 3, child: Text(lang.translate('particulars'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11))),
                            SizedBox(width: 60, child: Text('Vch Type', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11))),
                            SizedBox(width: 50, child: Text('Vch No.', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11))),
                            Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text(lang.translate('debit_label'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)))),
                            Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text(lang.translate('credit_label'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)))),
                            Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text('Balance', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)))),
                          ],
                        ),
                      ),
                      Expanded(
                        child: txs.isEmpty
                            ? Center(child: Text('No transactions recorded for this ledger.', style: TextStyle(color: themeProvider.textSecondary, fontSize: 12)))
                            : ListView.builder(
                                itemCount: txs.length,
                                itemBuilder: (context, index) {
                                  final tx = txs[index];
                                  final fmtDate = DateFormat('dd-MMM-yyyy').format(tx.date);

                                  return Container(
                                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                                    decoration: BoxDecoration(
                                      border: Border(bottom: BorderSide(color: themeProvider.borderPrimary.withOpacity(0.12), width: 0.5)),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(width: 80, child: Text(fmtDate, style: TextStyle(color: themeProvider.textPrimary, fontSize: 11))),
                                        Expanded(flex: 3, child: Text(tx.particulars, style: TextStyle(color: themeProvider.textPrimary, fontSize: 11, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 60, child: Text(tx.voucherType, style: TextStyle(color: themeProvider.textSecondary, fontSize: 10))),
                                        SizedBox(width: 50, child: Text(tx.voucherNo, style: TextStyle(color: themeProvider.textSecondary, fontSize: 10))),
                                        Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text(tx.debit > 0 ? tx.debit.toStringAsFixed(2) : '', style: TextStyle(color: themeProvider.textPrimary, fontSize: 11)))),
                                        Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text(tx.credit > 0 ? tx.credit.toStringAsFixed(2) : '', style: TextStyle(color: themeProvider.warningColor, fontSize: 11)))),
                                        Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text('${tx.balance.toStringAsFixed(2)} ${tx.isDebitBalance ? "Dr" : "Cr"}', style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 11)))),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          if (!isRetro && txs.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildLedgerVisualChart(txs, themeProvider),
          ],
        ],
      ),
    );
  }

  Widget _buildLedgerVisualChart(List<LedgerTransaction> txs, ThemeProvider themeProvider) {
    List<FlSpot> spots = [];
    double minVal = 0.0;
    double maxVal = 0.0;

    for (int i = 0; i < txs.length; i++) {
      final bal = txs[i].balance;
      spots.add(FlSpot(i.toDouble(), bal));
      if (bal > maxVal) maxVal = bal;
    }

    if (maxVal == 0) maxVal = 1000.0;

    return ThreeDContainer(
      isRetro: false,
      height: 130,
      padding: const EdgeInsets.all(10),
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Running Balance Trend',
            style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (txs.length - 1).toDouble(),
                minY: minVal,
                maxY: maxVal * 1.1,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: themeProvider.accentColor,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: themeProvider.accentColor.withOpacity(0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSectionHeader(
    ThemeProvider themeProvider,
    String title,
    double value,
    String currency, {
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: highlight
                  ? themeProvider.accentColor
                  : themeProvider.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            '$currency${value.toStringAsFixed(2)}',
            style: TextStyle(
              color: highlight
                  ? themeProvider.accentColor
                  : themeProvider.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportLineDetail(ThemeProvider themeProvider, ReportLineItem item, String currency) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.name,
            style: TextStyle(color: themeProvider.textSecondary, fontSize: 11),
          ),
          Text(
            '$currency${item.amount.toStringAsFixed(2)}',
            style: TextStyle(color: themeProvider.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeProvider themeProvider, String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 40, color: themeProvider.textSecondary.withOpacity(0.4)),
            const SizedBox(height: 12),
            Text(
              text,
              style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
