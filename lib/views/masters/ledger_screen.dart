import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ledger.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/language_provider.dart';
import '../../themes/app_theme.dart';
import '../../widgets/three_d_container.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedScreenState();
}

class _LedScreenState extends State<LedgerScreen> {
  final _formKey = GlobalKey<FormState>();

  // State
  Ledger? _selectedLedger; // null means we are in "Create" mode
  final _nameController = TextEditingController();
  final _aliasController = TextEditingController();
  final _openingBalanceController = TextEditingController(text: '0.0');
  String _selectedGroup = AccountGroups.capitalAccount;
  bool _isDebit = false; // default for capital account is credit

  @override
  void dispose() {
    _nameController.dispose();
    _aliasController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _selectedLedger = null;
      _nameController.clear();
      _aliasController.clear();
      _openingBalanceController.text = '0.0';
      _selectedGroup = AccountGroups.capitalAccount;
      _isDebit = false;
    });
  }

  void _loadLedger(Ledger ledger) {
    setState(() {
      _selectedLedger = ledger;
      _nameController.text = ledger.name;
      _aliasController.text = ledger.alias;
      _openingBalanceController.text = ledger.openingBalance.toString();
      _selectedGroup = ledger.groupName;
      _isDebit = ledger.isDebit;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AccountingProvider>(context, listen: false);
      final name = _nameController.text.trim();
      final alias = _aliasController.text.trim();
      final balance = double.tryParse(_openingBalanceController.text) ?? 0.0;

      // Duplicate check
      final existingLedger = provider.ledgers.any((l) =>
          l.name.toLowerCase() == name.toLowerCase() &&
          (_selectedLedger == null || l.id != _selectedLedger!.id));

      if (existingLedger) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ledger "$name" already exists.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_selectedLedger == null) {
        // Create Mode
        final newLedger = Ledger(
          id: 'ledger_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          alias: alias,
          groupName: _selectedGroup,
          openingBalance: balance,
          isDebit: _isDebit,
        );
        provider.createLedger(newLedger);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ledger created successfully.')),
        );
      } else {
        // Alter Mode
        final updatedLedger = Ledger(
          id: _selectedLedger!.id,
          name: name,
          alias: alias,
          groupName: _selectedGroup,
          openingBalance: balance,
          isDebit: _isDebit,
        );
        provider.updateLedger(updatedLedger);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ledger updated successfully.')),
        );
      }

      _resetForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AccountingProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final isRetro = themeProvider.isRetroTheme;

    final ledgersList = provider.ledgers;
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
          lang.translate('accounts_info'),
          style: TextStyle(
            color: themeProvider.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        color: themeProvider.bgPrimary,
        padding: const EdgeInsets.all(12),
        child: isMobile
            ? SingleChildScrollView(
                child: Column(
                  children: [
                    _buildFormCard(themeProvider, lang, isRetro, provider),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 400,
                      child: _buildListCard(themeProvider, lang, isRetro, provider, ledgersList),
                    ),
                  ],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // LEFT COLUMN: Form
                  Expanded(
                    flex: 4,
                    child: _buildFormCard(themeProvider, lang, isRetro, provider),
                  ),
                  const SizedBox(width: 12),
                  
                  // RIGHT COLUMN: Directory List
                  Expanded(
                    flex: 3,
                    child: _buildListCard(themeProvider, lang, isRetro, provider, ledgersList),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFormCard(ThemeProvider themeProvider, LanguageProvider lang, bool isRetro, AccountingProvider provider) {
    return ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedLedger == null
                  ? (isRetro ? '=== ${lang.translate('create_ledger').toUpperCase()} ===' : lang.translate('create_ledger'))
                  : (isRetro ? '=== ${lang.translate('alter_ledger').toUpperCase()} ===' : lang.translate('alter_ledger')),
              style: TextStyle(
                color: themeProvider.accentColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            
            // Ledger Name
            _buildTextField(
              controller: _nameController,
              label: lang.translate('name'),
              themeProvider: themeProvider,
              validator: (v) => v!.trim().isEmpty ? 'Ledger Name is required' : null,
            ),
            const SizedBox(height: 12),
            
            // Alias
            _buildTextField(
              controller: _aliasController,
              label: lang.translate('alias'),
              themeProvider: themeProvider,
            ),
            const SizedBox(height: 12),
            
            // Group Category Selection (Dropdown)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.translate('under_group'),
                  style: TextStyle(
                    color: themeProvider.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                ThreeDContainer(
                  isRetro: isRetro,
                  borderRadius: 6.0,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedGroup,
                      isExpanded: true,
                      dropdownColor: themeProvider.bgSurface,
                      style: TextStyle(color: themeProvider.textPrimary, fontSize: 13, fontFamily: isRetro ? 'Courier' : null),
                      items: AccountGroups.list.map((group) {
                        return DropdownMenuItem(
                          value: group,
                          child: Text(group, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedGroup = val;
                            _isDebit = AccountGroups.isDefaultDebit(val);
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Opening Balance & Type
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: _buildTextField(
                    controller: _openingBalanceController,
                    label: '${lang.translate('opening_balance')} (${provider.activeCompany?.currencySymbol ?? '₹'})',
                    themeProvider: themeProvider,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      if (v!.trim().isNotEmpty && double.tryParse(v) == null) {
                        return 'Invalid number';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dr/Cr',
                        style: TextStyle(
                          color: Colors.transparent, // alignment filler
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ThreeDContainer(
                        isRetro: isRetro,
                        isClickable: true,
                        borderRadius: 6,
                        onTap: () {
                          setState(() {
                            _isDebit = !_isDebit;
                          });
                        },
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          child: Text(
                            _isDebit ? 'Dr' : 'Cr',
                            style: TextStyle(
                              color: _isDebit ? themeProvider.accentColor : themeProvider.warningColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (_selectedLedger != null)
                  ThreeDContainer(
                    isRetro: isRetro,
                    isClickable: true,
                    borderDark: themeProvider.warningColor,
                    borderLight: themeProvider.warningColor.withOpacity(0.4),
                    onTap: () {
                      if (_selectedLedger!.id == 'ledger_cash' ||
                          _selectedLedger!.id == 'ledger_pl') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cannot delete default system ledgers.')),
                        );
                        return;
                      }
                      provider.deleteLedger(_selectedLedger!.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ledger deleted successfully.')),
                      );
                      _resetForm();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text(
                        lang.translate('delete'),
                        style: TextStyle(color: themeProvider.warningColor, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  onTap: _resetForm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Text(
                      lang.translate('reset'),
                      style: TextStyle(color: themeProvider.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  surfaceColor: isRetro ? null : themeProvider.accentColor,
                  onTap: _submitForm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                      _selectedLedger == null ? lang.translate('create') : lang.translate('alter'),
                      style: TextStyle(
                        color: isRetro ? themeProvider.textPrimary : Colors.black, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(
    ThemeProvider themeProvider, 
    LanguageProvider lang, 
    bool isRetro, 
    AccountingProvider provider, 
    List<Ledger> ledgersList,
  ) {
    return ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isRetro ? '=== ${lang.translate('list_ledgers').toUpperCase()} ===' : lang.translate('list_ledgers'),
            style: TextStyle(
              color: themeProvider.accentColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: ledgersList.length,
              itemBuilder: (context, index) {
                final ledger = ledgersList[index];
                final isCurrent = _selectedLedger?.id == ledger.id;

                return ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  margin: const EdgeInsets.only(bottom: 6),
                  borderRadius: 6.0,
                  surfaceColor: isCurrent 
                      ? themeProvider.highlightBg.withOpacity(0.3)
                      : themeProvider.bgSecondary,
                  onTap: () => _loadLedger(ledger),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    hoverColor: themeProvider.highlightBg.withOpacity(0.1),
                    title: Text(
                      ledger.name,
                      style: TextStyle(
                        color: themeProvider.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      ledger.groupName,
                      style: TextStyle(color: themeProvider.textSecondary, fontSize: 11),
                    ),
                    trailing: Text(
                      '${provider.activeCompany?.currencySymbol ?? '₹'}${ledger.openingBalance} ${ledger.isDebit ? 'Dr' : 'Cr'}',
                      style: TextStyle(
                        color: ledger.isDebit ? themeProvider.textPrimary : themeProvider.warningColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    required ThemeProvider themeProvider,
  }) {
    final isRetro = themeProvider.isRetroTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: themeProvider.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          style: TextStyle(color: themeProvider.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            fillColor: themeProvider.bgSecondary,
            filled: true,
            errorStyle: TextStyle(color: themeProvider.warningColor, fontWeight: FontWeight.bold, fontSize: 10),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: themeProvider.borderPrimary, width: isRetro ? 1.5 : 1),
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: themeProvider.accentColor, width: 1.5),
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: themeProvider.warningColor, width: 1.5),
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: themeProvider.warningColor, width: 1.5),
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
            ),
          ),
        ),
      ],
    );
  }
}
