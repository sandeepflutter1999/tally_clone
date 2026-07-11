import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/voucher.dart';
import '../../models/ledger.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/language_provider.dart';
import '../../themes/app_theme.dart';
import '../../widgets/three_d_container.dart';
import '../../widgets/three_d_date_picker.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  final FocusNode _keyboardFocusNode = FocusNode();
  VoucherType _activeType = VoucherType.receipt; // default to receipt
  final List<VoucherRowInput> _rows = [];
  final TextEditingController _narrationController = TextEditingController();
  DateTime _voucherDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _resetVoucher();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keyboardFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    _narrationController.dispose();
    for (var row in _rows) {
      row.amountController.dispose();
    }
    super.dispose();
  }

  void _resetVoucher() {
    _narrationController.clear();
    for (var r in _rows) {
      r.amountController.dispose();
    }
    _rows.clear();

    bool firstIsDebit = true;
    if (_activeType == VoucherType.receipt || _activeType == VoucherType.contra) {
      firstIsDebit = false;
    }

    _rows.add(VoucherRowInput(isDebit: firstIsDebit));
    _rows.add(VoucherRowInput(isDebit: !firstIsDebit));
    setState(() {});
  }

  void _switchVoucherType(VoucherType type) {
    setState(() {
      _activeType = type;
      _resetVoucher();
    });
  }

  void _addRow() {
    final diff = _getDifference();
    final neededDebit = diff > 0;
    final absDiff = diff.abs();

    final newRow = VoucherRowInput(
      isDebit: neededDebit,
      amount: absDiff > 0.01 ? absDiff : 0.0,
    );
    
    setState(() {
      _rows.add(newRow);
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A voucher must have at least 2 rows.')),
      );
      return;
    }
    setState(() {
      _rows[index].amountController.dispose();
      _rows.removeAt(index);
    });
  }

  double _getDebitTotal() {
    double total = 0.0;
    for (var row in _rows) {
      if (row.isDebit) {
        total += double.tryParse(row.amountController.text) ?? 0.0;
      }
    }
    return total;
  }

  double _getCreditTotal() {
    double total = 0.0;
    for (var row in _rows) {
      if (!row.isDebit) {
        total += double.tryParse(row.amountController.text) ?? 0.0;
      }
    }
    return total;
  }

  double _getDifference() {
    return _getDebitTotal() - _getCreditTotal();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.f4) {
        _switchVoucherType(VoucherType.contra);
      } else if (event.logicalKey == LogicalKeyboardKey.f5) {
        _switchVoucherType(VoucherType.payment);
      } else if (event.logicalKey == LogicalKeyboardKey.f6) {
        _switchVoucherType(VoucherType.receipt);
      } else if (event.logicalKey == LogicalKeyboardKey.f7) {
        _switchVoucherType(VoucherType.journal);
      } else if (event.logicalKey == LogicalKeyboardKey.f8) {
        _switchVoucherType(VoucherType.sales);
      } else if (event.logicalKey == LogicalKeyboardKey.f9) {
        _switchVoucherType(VoucherType.purchase);
      }
    }
  }

  Future<void> _selectDate() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final picked = await ThreeDDatePicker.show(
      context,
      initialDate: _voucherDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      isRetro: themeProvider.isRetroTheme,
      themeProvider: themeProvider,
    );
    if (picked != null) {
      setState(() {
        _voucherDate = picked;
      });
    }
  }

  void _saveVoucher() {
    final provider = Provider.of<AccountingProvider>(context, listen: false);

    // Validate rows
    List<LedgerEntry> entries = [];
    for (int i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      if (row.selectedLedgerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select a ledger for row ${i + 1}.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final amt = double.tryParse(row.amountController.text) ?? 0.0;
      if (amt <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter a valid amount for row ${i + 1}.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      entries.add(LedgerEntry(
        ledgerId: row.selectedLedgerId!,
        amount: amt,
        isDebit: row.isDebit,
      ));
    }

    final diff = _getDifference();
    if (diff.abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Voucher is unbalanced. Difference: ${provider.activeCompany?.currencySymbol ?? '₹'}${diff.abs().toStringAsFixed(2)}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final voucher = Voucher(
      id: 'vch_${DateTime.now().millisecondsSinceEpoch}',
      voucherNo: provider.getNextVoucherNo(_activeType),
      date: _voucherDate,
      type: _activeType,
      entries: entries,
      narration: _narrationController.text.trim(),
    );

    provider.addVoucher(voucher);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voucher recorded successfully!')),
    );
    _resetVoucher();
    _keyboardFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AccountingProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final isRetro = themeProvider.isRetroTheme;
    final currency = provider.activeCompany?.currencySymbol ?? '₹';

    final drTotal = _getDebitTotal();
    final crTotal = _getCreditTotal();
    final diff = _getDifference().abs();

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: themeProvider.bgSecondary,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: themeProvider.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            isRetro
                ? '${lang.translate('voucher_creation')} (${_activeType.name.toUpperCase()})'
                : '${lang.translate('voucher_creation')} - ${_activeType.name}',
            style: TextStyle(
              color: themeProvider.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: isMobile ? 14 : 18,
            ),
          ),
        ),
        body: Container(
          color: themeProvider.bgPrimary,
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // LEFT / MAIN: Voucher Editor
                    Expanded(
                      child: Column(
                        children: [
                          // Header (Voucher No and Date)
                          ThreeDContainer(
                            isRetro: isRetro,
                            borderRadius: 8,
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'No. ',
                                      style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      provider.getNextVoucherNo(_activeType),
                                      style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: _selectDate,
                                  child: Row(
                                    children: [
                                      Text(
                                        'Date: ',
                                        style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      Text(
                                        DateFormat('dd-MMM-yyyy').format(_voucherDate),
                                        style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, decoration: TextDecoration.underline, fontSize: 13),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.calendar_today, size: 12, color: themeProvider.accentColor),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Grid / Rows Panel with Horizontal Scroll on mobile
                          Expanded(
                            child: ThreeDContainer(
                              isRetro: isRetro,
                              borderRadius: 12.0,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: 650, // Minimum scrollable width to fit columns nicely
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Table Header
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                        color: themeProvider.bgSecondary,
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 55,
                                              child: Text('Dr/Cr', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              flex: 3,
                                              child: Text(lang.translate('particulars'), style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: Text('${lang.translate('debit_label')} ($currency)', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: Text('${lang.translate('credit_label')} ($currency)', style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11)),
                                              ),
                                            ),
                                            const SizedBox(width: 40),
                                          ],
                                        ),
                                      ),
                                      
                                      // Rows List
                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: _rows.length,
                                          itemBuilder: (context, index) {
                                            return _buildVoucherRow(index, provider, themeProvider);
                                          },
                                        ),
                                      ),
                                      
                                      // Totals Row
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                        decoration: BoxDecoration(
                                          color: themeProvider.bgSecondary,
                                          border: Border(top: BorderSide(color: themeProvider.borderPrimary, width: isRetro ? 1.5 : 1)),
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 63),
                                            Expanded(
                                              flex: 3,
                                              child: Text(
                                                'Total:',
                                                style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: Text(
                                                  drTotal.toStringAsFixed(2),
                                                  style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: Text(
                                                  crTotal.toStringAsFixed(2),
                                                  style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 40),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Narration and Save Action
                          ThreeDContainer(
                            isRetro: isRetro,
                            borderRadius: 12.0,
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      lang.translate('narration_label'),
                                      style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _narrationController,
                                        style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                                        decoration: InputDecoration(
                                          hintText: 'Enter narrative details...',
                                          hintStyle: TextStyle(color: themeProvider.textSecondary.withOpacity(0.5), fontSize: 12),
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          if (diff > 0.01) ...[
                                            Icon(Icons.warning_amber_rounded, color: themeProvider.warningColor, size: 14),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                '${lang.translate('unbalanced')} $currency${diff.toStringAsFixed(2)}',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: themeProvider.warningColor, fontWeight: FontWeight.bold, fontSize: 11),
                                              ),
                                            ),
                                          ] else ...[
                                            Icon(Icons.check_circle_outline, color: themeProvider.successColor, size: 14),
                                            const SizedBox(width: 4),
                                            Text(
                                              lang.translate('balanced'),
                                              style: TextStyle(color: themeProvider.successColor, fontWeight: FontWeight.bold, fontSize: 11),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        ThreeDContainer(
                                          isRetro: isRetro,
                                          isClickable: true,
                                          onTap: _addRow,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            child: Text(
                                              lang.translate('add_row'),
                                              style: TextStyle(color: themeProvider.textPrimary, fontWeight: FontWeight.bold, fontSize: 11),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ThreeDContainer(
                                          isRetro: isRetro,
                                          isClickable: true,
                                          surfaceColor: isRetro ? null : themeProvider.accentColor,
                                          onTap: _saveVoucher,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                            child: Text(
                                              lang.translate('save_voucher'),
                                              style: TextStyle(
                                                color: isRetro ? themeProvider.textPrimary : Colors.black, 
                                                fontWeight: FontWeight.bold, 
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // RIGHT: Sidebar buttons (only on desktop/tablet)
                    if (!isMobile) ...[
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 150,
                        child: ThreeDContainer(
                          isRetro: isRetro,
                          borderRadius: 12,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: Text(
                                  isRetro ? '=== VOUCHERS ===' : 'Voucher Type',
                                  style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTypeButton(VoucherType.contra, themeProvider),
                              _buildTypeButton(VoucherType.payment, themeProvider),
                              _buildTypeButton(VoucherType.receipt, themeProvider),
                              _buildTypeButton(VoucherType.journal, themeProvider),
                              _buildTypeButton(VoucherType.sales, themeProvider),
                              _buildTypeButton(VoucherType.purchase, themeProvider),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // BOTTOM SCROLLABLE BAR: Mobile shortcut vouchers ribbon
              if (isMobile) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildMobileTypeButton(VoucherType.contra, themeProvider),
                      _buildMobileTypeButton(VoucherType.payment, themeProvider),
                      _buildMobileTypeButton(VoucherType.receipt, themeProvider),
                      _buildMobileTypeButton(VoucherType.journal, themeProvider),
                      _buildMobileTypeButton(VoucherType.sales, themeProvider),
                      _buildMobileTypeButton(VoucherType.purchase, themeProvider),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(VoucherType type, ThemeProvider themeProvider) {
    final isSelected = _activeType == type;
    final isRetro = themeProvider.isRetroTheme;

    return ThreeDContainer(
      isRetro: isRetro,
      isClickable: true,
      margin: const EdgeInsets.only(bottom: 8),
      surfaceColor: isSelected ? themeProvider.highlightBg : themeProvider.bgSecondary,
      onTap: () => _switchVoucherType(type),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              type.shortCode,
              style: TextStyle(
                color: isSelected ? Colors.white : themeProvider.hotkeyColor,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            Text(
              type.name,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 10, 
                color: isSelected ? Colors.white : themeProvider.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileTypeButton(VoucherType type, ThemeProvider themeProvider) {
    final isSelected = _activeType == type;
    final isRetro = themeProvider.isRetroTheme;

    return ThreeDContainer(
      isRetro: isRetro,
      isClickable: true,
      margin: const EdgeInsets.only(right: 8),
      borderRadius: 8.0,
      surfaceColor: isSelected ? themeProvider.highlightBg : themeProvider.bgSecondary,
      onTap: () => _switchVoucherType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              type.shortCode,
              style: TextStyle(
                color: isSelected ? Colors.white : themeProvider.hotkeyColor,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
            Text(
              type.name,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 9, 
                color: isSelected ? Colors.white : themeProvider.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherRow(int index, AccountingProvider provider, ThemeProvider themeProvider) {
    final row = _rows[index];
    final isRetro = themeProvider.isRetroTheme;
    final ledgers = provider.ledgers;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: themeProvider.borderPrimary.withOpacity(0.2), width: 0.5)),
      ),
      child: Row(
        children: [
          // Dr/Cr Toggle
          SizedBox(
            width: 55,
            child: ThreeDContainer(
              isRetro: isRetro,
              isClickable: true,
              borderRadius: 4,
              onTap: () {
                setState(() {
                  row.isDebit = !row.isDebit;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                alignment: Alignment.center,
                child: Text(
                  row.isDebit ? 'Dr' : 'Cr',
                  style: TextStyle(
                    color: row.isDebit ? themeProvider.accentColor : themeProvider.warningColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          
          // Ledger Selector
          Expanded(
            flex: 3,
            child: ThreeDContainer(
              isRetro: isRetro,
              borderRadius: 4,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: row.selectedLedgerId,
                  isExpanded: true,
                  hint: Text('Select Ledger...', style: TextStyle(color: themeProvider.textSecondary.withOpacity(0.5), fontSize: 12)),
                  dropdownColor: themeProvider.bgSurface,
                  style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                  items: ledgers.map((l) {
                    return DropdownMenuItem(
                      value: l.id,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l.name, style: const TextStyle(fontSize: 12)),
                          Text(
                            '(${l.groupName})',
                            style: TextStyle(color: themeProvider.textSecondary, fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      row.selectedLedgerId = val;
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Debit Amount
          Expanded(
            flex: 1,
            child: Visibility(
              visible: row.isDebit,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: TextFormField(
                controller: row.amountController,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                decoration: InputDecoration(
                  fillColor: themeProvider.bgSecondary,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: themeProvider.borderPrimary.withOpacity(0.5)),
                    borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(4),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: themeProvider.accentColor),
                    borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(4),
                  ),
                ),
                onChanged: (v) {
                  setState(() {});
                },
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Credit Amount
          Expanded(
            flex: 1,
            child: Visibility(
              visible: !row.isDebit,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: TextFormField(
                controller: row.amountController,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: themeProvider.textPrimary, fontSize: 12),
                decoration: InputDecoration(
                  fillColor: themeProvider.bgSecondary,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: themeProvider.borderPrimary.withOpacity(0.5)),
                    borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(4),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: themeProvider.accentColor),
                    borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(4),
                  ),
                ),
                onChanged: (v) {
                  setState(() {});
                },
              ),
            ),
          ),
          
          // Remove button
          SizedBox(
            width: 40,
            child: IconButton(
              icon: Icon(Icons.remove_circle_outline, color: themeProvider.warningColor, size: 16),
              onPressed: () => _removeRow(index),
            ),
          ),
        ],
      ),
    );
  }
}

class VoucherRowInput {
  bool isDebit;
  String? selectedLedgerId;
  final TextEditingController amountController;

  VoucherRowInput({
    required this.isDebit,
    this.selectedLedgerId,
    double amount = 0.0,
  }) : amountController = TextEditingController(text: amount > 0 ? amount.toString() : '');
}
