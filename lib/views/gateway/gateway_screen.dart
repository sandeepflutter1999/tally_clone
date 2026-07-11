import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/language_provider.dart';
import '../../themes/app_theme.dart';
import '../../models/voucher.dart';
import '../../widgets/three_d_container.dart';
import '../masters/ledger_screen.dart';
import '../vouchers/voucher_screen.dart';
import '../reports/reports_screen.dart';

class GatewayScreen extends StatefulWidget {
  const GatewayScreen({super.key});

  @override
  State<GatewayScreen> createState() => _GatewayScreenState();
}

class _GatewayScreenState extends State<GatewayScreen> {
  int _selectedIndex = 0;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<GatewayMenuItem> _getMenuItems(BuildContext context, AccountingProvider provider, LanguageProvider lang) {
    return [
      // MASTERS
      GatewayMenuItem(lang.translate('accounts_info'), 'A', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LedgerScreen()),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('masters')),
      
      // TRANSACTIONS
      GatewayMenuItem(lang.translate('accounting_vouchers'), 'V', 11, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const VoucherScreen()),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('transactions')),
      
      // REPORTS
      GatewayMenuItem(lang.translate('trial_balance'), 'T', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen(initialTab: 0)),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('reports')),
      GatewayMenuItem(lang.translate('balance_sheet'), 'B', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen(initialTab: 1)),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('reports')),
      GatewayMenuItem(lang.translate('profit_loss'), 'P', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen(initialTab: 2)),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('reports')),
      GatewayMenuItem(lang.translate('day_book'), 'D', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen(initialTab: 3)),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('reports')),
      GatewayMenuItem(lang.translate('ratio_analysis'), 'R', 0, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen(initialTab: 4)),
        ).then((_) => _focusNode.requestFocus());
      }, category: lang.translate('reports')),
      
      // SYSTEM
      GatewayMenuItem(lang.translate('shut_company'), 'S', 0, () {
        provider.shutCompany();
      }, category: lang.translate('system')),
    ];
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final provider = Provider.of<AccountingProvider>(context, listen: false);
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      final items = _getMenuItems(context, provider, lang);

      // Handle Arrow Keys
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        setState(() {
          _selectedIndex = (_selectedIndex + 1) % items.length;
        });
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        setState(() {
          _selectedIndex = (_selectedIndex - 1 + items.length) % items.length;
        });
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        items[_selectedIndex].onTap();
      } else {
        // Handle character hotkeys
        final char = event.character?.toUpperCase();
        if (char != null) {
          for (var item in items) {
            if (item.hotkey == char) {
              item.onTap();
              break;
            }
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AccountingProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final isRetro = themeProvider.isRetroTheme;
    final company = provider.activeCompany;

    if (company == null) {
      return const SizedBox.shrink(); // Safety check
    }

    final items = _getMenuItems(context, provider, lang);
    final dateString = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final fyStart = DateFormat('d-MMM-yyyy').format(company.financialYearFrom);
    final fyEnd = DateFormat('d-MMM-yyyy').format(company.financialYearFrom.add(const Duration(days: 365)));

    // Group items by category for rendering
    final Map<String, List<GatewayMenuItem>> categorizedItems = {};
    for (var item in items) {
      categorizedItems.putIfAbsent(item.category, () => []).add(item);
    }

    // Dynamic list for index mapping
    final List<dynamic> flatDisplayList = [];
    int counter = 0;
    categorizedItems.forEach((category, catItems) {
      flatDisplayList.add(category); // Label for Category Header
      for (var item in catItems) {
        flatDisplayList.add({'item': item, 'index': counter++});
      }
    });

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: Container(
          color: themeProvider.bgPrimary,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Top Stats Banner / Action Bar
              _buildTopBar(themeProvider, company, lang, isMobile),
              const SizedBox(height: 12),
              
              // Responsive Layout
              Expanded(
                child: isMobile
                    ? SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildLeftPane(themeProvider, company, provider, lang, fyStart, fyEnd, dateString, isMobile),
                            const SizedBox(height: 16),
                            _buildRightPane(themeProvider, lang, flatDisplayList, categorizedItems, isMobile),
                          ],
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // LEFT PANE: Active Company Status
                          Expanded(
                            flex: 4,
                            child: _buildLeftPane(themeProvider, company, provider, lang, fyStart, fyEnd, dateString, false),
                          ),
                          const SizedBox(width: 12),
                          
                          // RIGHT PANE: Gateway Menu Box
                          Expanded(
                            flex: 3,
                            child: _buildRightPane(themeProvider, lang, flatDisplayList, categorizedItems, false),
                          ),
                        ],
                      ),
              ),
              
              // Bottom Footer Shortcuts Info
              const SizedBox(height: 10),
              _buildFooter(themeProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ThemeProvider themeProvider, company, LanguageProvider lang, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;
    return ThreeDContainer(
      isRetro: isRetro,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(Icons.business, color: themeProvider.accentColor, size: isMobile ? 16 : 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMobile ? company.name : '${lang.translate('gateway_title')} - ${company.name}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: themeProvider.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 13 : 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              // Language Selector
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: themeProvider.bgPrimary,
                  border: Border.all(color: themeProvider.borderPrimary),
                  borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<AppLanguage>(
                    value: lang.currentLanguage,
                    dropdownColor: themeProvider.bgSurface,
                    style: TextStyle(
                      color: themeProvider.textPrimary, 
                      fontSize: 10, 
                      fontFamily: isRetro ? 'Courier' : null,
                      fontWeight: FontWeight.bold,
                    ),
                    items: AppLanguage.values.map((l) {
                      return DropdownMenuItem(
                        value: l,
                        child: Text(l.code.toUpperCase()), // Keep code on mobile to save space
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        lang.changeLanguage(val);
                      }
                    },
                  ),
                ),
              ),
              // Theme Toggle
              ThreeDContainer(
                isRetro: isRetro,
                isClickable: true,
                onTap: () => themeProvider.toggleTheme(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      Icon(isRetro ? Icons.wb_sunny_outlined : Icons.nightlight_round, size: 12, color: themeProvider.textPrimary),
                      if (!isMobile) ...[
                        const SizedBox(width: 6),
                        Text(
                          isRetro ? 'THEME (F11)' : 'Theme',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: themeProvider.textPrimary),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeftPane(
    ThemeProvider themeProvider,
    company,
    AccountingProvider provider,
    LanguageProvider lang,
    String fyStart,
    String fyEnd,
    String dateString,
    bool isMobile,
  ) {
    final isRetro = themeProvider.isRetroTheme;
    final lastVoucher = provider.vouchers.isEmpty ? 'No Vouchers' : DateFormat('dd-MMM-yyyy').format(provider.vouchers.last.date);

    return ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: themeProvider.borderPrimary, width: isRetro ? 2 : 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(lang.translate('current_period'), style: TextStyle(color: themeProvider.textSecondary, fontSize: 10)),
                Text(lang.translate('current_date'), style: TextStyle(color: themeProvider.textSecondary, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$fyStart to $fyEnd', style: TextStyle(color: themeProvider.textPrimary, fontSize: 12)),
              Text(dateString, style: TextStyle(color: themeProvider.textPrimary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isRetro ? '=== ${lang.translate('active_companies')} ===' : lang.translate('active_companies'),
            style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          ThreeDContainer(
            isRetro: isRetro,
            padding: const EdgeInsets.all(10),
            borderRadius: 8.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      company.name,
                      style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      'Active',
                      style: TextStyle(color: themeProvider.successColor, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ],
                ),
                const Divider(height: 12),
                _buildLeftPaneRow(themeProvider, '${lang.translate('state')}:', company.state),
                _buildLeftPaneRow(themeProvider, '${lang.translate('country')}:', company.country),
                _buildLeftPaneRow(themeProvider, '${lang.translate('currency_symbol')}:', company.currencySymbol),
                _buildLeftPaneRow(themeProvider, lang.translate('last_entry'), lastVoucher),
                _buildLeftPaneRow(themeProvider, lang.translate('total_transactions'), '${provider.vouchers.length}'),
              ],
            ),
          ),
          if (!isMobile) ...[
            const Spacer(),
            _buildModernChartSummary(provider, themeProvider, lang),
          ] else ...[
            const SizedBox(height: 12),
            if (!isRetro) _buildModernChartSummary(provider, themeProvider, lang),
          ]
        ],
      ),
    );
  }

  Widget _buildLeftPaneRow(ThemeProvider themeProvider, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: themeProvider.textSecondary, fontSize: 11)),
          Text(value, style: TextStyle(color: themeProvider.textPrimary, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildModernChartSummary(AccountingProvider provider, ThemeProvider themeProvider, LanguageProvider lang) {
    final pl = provider.getProfitAndLoss();
    final bs = provider.getBalanceSheet();
    return ThreeDContainer(
      isRetro: false,
      padding: const EdgeInsets.all(10),
      borderRadius: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.translate('quick_stats'),
            style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(lang.translate('net_profit'), style: TextStyle(color: themeProvider.textSecondary, fontSize: 11)),
              Text(
                '${provider.activeCompany?.currencySymbol ?? ''}${pl.netProfit.toStringAsFixed(2)}',
                style: TextStyle(
                  color: pl.netProfit >= 0 ? themeProvider.successColor : themeProvider.warningColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(lang.translate('total_assets'), style: TextStyle(color: themeProvider.textSecondary, fontSize: 11)),
              Text(
                '${provider.activeCompany?.currencySymbol ?? ''}${bs.totalAssets.toStringAsFixed(2)}',
                style: TextStyle(color: themeProvider.textPrimary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightPane(
    ThemeProvider themeProvider,
    LanguageProvider lang,
    List<dynamic> flatDisplayList,
    Map<String, List<GatewayMenuItem>> categorizedItems,
    bool isMobile,
  ) {
    final isRetro = themeProvider.isRetroTheme;

    return ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Menu Title Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: isRetro ? themeProvider.menuHeaderBg : themeProvider.bgSecondary,
            child: Center(
              child: Text(
                lang.translate('gateway_title'),
                style: TextStyle(
                  color: themeProvider.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
          
          // Menu Items List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: flatDisplayList.length,
            itemBuilder: (context, index) {
              final row = flatDisplayList[index];

              if (row is String) {
                // Category Header
                return Padding(
                  padding: const EdgeInsets.only(left: 20.0, top: 8.0, bottom: 4.0),
                  child: Text(
                    row,
                    style: TextStyle(
                      color: themeProvider.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                );
              }

              // Normal Menu Item
              final Map itemData = row as Map;
              final GatewayMenuItem item = itemData['item'];
              final int globalIdx = itemData['index'];
              final isSelected = globalIdx == _selectedIndex;

              return InkWell(
                onTap: item.onTap,
                onHover: (hovering) {
                  if (hovering) {
                    setState(() {
                      _selectedIndex = globalIdx;
                    });
                  }
                },
                child: Container(
                  color: isSelected ? themeProvider.highlightBg : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: isRetro ? 'Courier' : null,
                              fontSize: 13,
                              fontWeight: isRetro ? FontWeight.bold : FontWeight.w500,
                              color: isSelected
                                  ? themeProvider.highlightText
                                  : themeProvider.textPrimary,
                            ),
                            children: _buildHighlightedLabel(item, isSelected, themeProvider),
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.arrow_right,
                          color: isSelected ? themeProvider.highlightText : themeProvider.accentColor,
                          size: 14,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _buildHighlightedLabel(GatewayMenuItem item, bool isSelected, ThemeProvider themeProvider) {
    final list = <InlineSpan>[];
    final label = item.label;
    final index = item.hotkeyIndex;
    
    if (index >= label.length || index < 0) {
      list.add(TextSpan(text: label));
      return list;
    }

    if (index > 0) {
      list.add(TextSpan(text: label.substring(0, index)));
    }

    list.add(TextSpan(
      text: label.substring(index, index + 1),
      style: TextStyle(
        color: isSelected 
            ? (themeProvider.isRetroTheme ? const Color(0xFFFF5555) : const Color(0xFFFFE600)) 
            : themeProvider.hotkeyColor,
        fontWeight: FontWeight.bold,
        decoration: TextDecoration.underline,
      ),
    ));

    if (index + 1 < label.length) {
      list.add(TextSpan(text: label.substring(index + 1)));
    }

    return list;
  }

  Widget _buildFooter(ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      decoration: BoxDecoration(
        color: themeProvider.bgSecondary,
        borderRadius: themeProvider.isRetroTheme ? BorderRadius.zero : BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          'Use ↑/↓ Arrow Keys to navigate, Enter to select, or press highlighted red character hotkeys directly.',
          textAlign: TextAlign.center,
          style: TextStyle(color: themeProvider.textSecondary, fontSize: 10, fontStyle: FontStyle.italic),
        ),
      ),
    );
  }
}

class GatewayMenuItem {
  final String label;
  final String hotkey;
  final int hotkeyIndex;
  final VoidCallback onTap;
  final String category;

  GatewayMenuItem(
    this.label,
    this.hotkey,
    this.hotkeyIndex,
    this.onTap, {
    required this.category,
  });
}
