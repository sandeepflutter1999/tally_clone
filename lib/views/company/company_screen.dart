import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/company.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/language_provider.dart';
import '../../themes/app_theme.dart';
import '../../widgets/three_d_container.dart';
import '../../widgets/three_d_date_picker.dart';

class CompanyScreen extends StatefulWidget {
  const CompanyScreen({super.key});

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  bool _isCreating = false;
  final _formKey = GlobalKey<FormState>();

  // Form Fields
  final _nameController = TextEditingController();
  final _mailingNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _stateController = TextEditingController(text: 'Punjab');
  final _countryController = TextEditingController(text: 'India');
  final _currencyController = TextEditingController(text: '₹');
  DateTime _fyFrom = DateTime(DateTime.now().year, 4, 1);
  DateTime _booksFrom = DateTime(DateTime.now().year, 4, 1);

  @override
  void dispose() {
    _nameController.dispose();
    _mailingNameController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isFy) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final DateTime? picked = await ThreeDDatePicker.show(
      context,
      initialDate: isFy ? _fyFrom : _booksFrom,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      isRetro: themeProvider.isRetroTheme,
      themeProvider: themeProvider,
    );
    if (picked != null) {
      setState(() {
        if (isFy) {
          _fyFrom = picked;
          _booksFrom = picked;
        } else {
          _booksFrom = picked;
        }
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AccountingProvider>(context, listen: false);
      final newCompany = Company(
        id: 'comp_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        mailingName: _mailingNameController.text.trim().isNotEmpty
            ? _mailingNameController.text.trim()
            : _nameController.text.trim(),
        address: _addressController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        financialYearFrom: _fyFrom,
        booksBeginningFrom: _booksFrom,
        currencySymbol: _currencyController.text.trim(),
      );

      provider.createCompany(newCompany);
      setState(() {
        _isCreating = false;
        _nameController.clear();
        _mailingNameController.clear();
        _addressController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AccountingProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final isRetro = themeProvider.isRetroTheme;
    
    // Media Query for responsive spacing
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final isMobile = screenWidth < 680;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeProvider.bgSecondary,
        elevation: 0,
        title: Text(
          lang.translate('company_info'),
          style: TextStyle(
            color: themeProvider.textPrimary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: isMobile ? 15 : 18,
          ),
        ),
        actions: [
          // Language Selector
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: themeProvider.bgPrimary,
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
              border: Border.all(color: themeProvider.borderPrimary),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<AppLanguage>(
                value: lang.currentLanguage,
                dropdownColor: themeProvider.bgSurface,
                style: TextStyle(
                  color: themeProvider.textPrimary, 
                  fontSize: 11, 
                  fontFamily: isRetro ? 'Courier' : null,
                  fontWeight: FontWeight.bold,
                ),
                items: AppLanguage.values.map((l) {
                  return DropdownMenuItem(
                    value: l,
                    child: Text(l.displayName),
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
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(
              isRetro ? Icons.wb_sunny_outlined : Icons.nightlight_round,
              color: themeProvider.textPrimary,
              size: 20,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isRetro 
              ? null 
              : const LinearGradient(
                  colors: [Color(0xFF070810), Color(0xFF0C0F22), Color(0xFF13153A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isCreating) ...[
                  _buildCompanyListCard(provider, themeProvider, lang, screenWidth, isMobile),
                ] else ...[
                  _buildCreateCompanyCard(themeProvider, lang, screenWidth, isMobile),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyListCard(
    AccountingProvider provider, 
    ThemeProvider themeProvider,
    LanguageProvider lang,
    double screenWidth,
    bool isMobile,
  ) {
    final isRetro = themeProvider.isRetroTheme;
    final companies = provider.companies;

    return ThreeDContainer(
      isRetro: isRetro,
      width: isMobile ? screenWidth - 32 : 550,
      borderRadius: 16.0,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              isRetro ? '=== ${lang.translate('select_company').toUpperCase()} ===' : lang.translate('select_company'),
              style: TextStyle(
                color: themeProvider.accentColor,
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (companies.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Text(
                  isRetro ? 'NO COMPANIES CREATED YET.' : 'No companies found. Create one to begin.',
                  style: TextStyle(color: themeProvider.textSecondary, fontSize: 13),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: companies.length,
              itemBuilder: (context, index) {
                final company = companies[index];
                return ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  margin: const EdgeInsets.only(bottom: 10),
                  borderRadius: 8.0,
                  onTap: () => provider.selectCompany(company),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    hoverColor: themeProvider.highlightBg.withOpacity(0.1),
                    title: Text(
                      company.name,
                      style: TextStyle(
                        color: themeProvider.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      '${company.state}, ${company.country} | FY: ${DateFormat('yyyy').format(company.financialYearFrom)}',
                      style: TextStyle(color: themeProvider.textSecondary, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_forward_ios, size: 14, color: themeProvider.accentColor),
                          onPressed: () => provider.selectCompany(company),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, size: 16, color: themeProvider.warningColor),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: themeProvider.bgSurface,
                                title: Text(isRetro ? 'SHUT/DELETE COMPANY?' : 'Delete Company?'),
                                content: Text('Are you sure you want to delete ${company.name}? All data will be lost.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: Text(lang.translate('cancel'), style: TextStyle(color: themeProvider.textSecondary)),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteCompany(company.id);
                                      Navigator.pop(ctx);
                                    },
                                    child: Text(lang.translate('delete'), style: TextStyle(color: themeProvider.warningColor)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 20),
          Center(
            child: ThreeDContainer(
              isRetro: isRetro,
              isClickable: true,
              surfaceColor: isRetro ? null : const Color(0xFF00E676),
              onTap: () {
                setState(() {
                  _isCreating = true;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: isRetro ? themeProvider.textPrimary : Colors.black, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      isRetro ? 'CREATE COMPANY (C)' : lang.translate('create_company'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: isRetro ? themeProvider.textPrimary : Colors.black,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateCompanyCard(ThemeProvider themeProvider, LanguageProvider lang, double screenWidth, bool isMobile) {
    final isRetro = themeProvider.isRetroTheme;

    return ThreeDContainer(
      isRetro: isRetro,
      width: isMobile ? screenWidth - 32 : 550,
      borderRadius: 16.0,
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                isRetro ? '=== ${lang.translate('create_company').toUpperCase()} ===' : lang.translate('create_company'),
                style: TextStyle(
                  color: themeProvider.accentColor,
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _nameController,
              label: lang.translate('name'),
              validator: (v) => v!.isEmpty ? 'Please enter company name' : null,
              themeProvider: themeProvider,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _mailingNameController,
              label: lang.translate('mailing_name'),
              themeProvider: themeProvider,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _addressController,
              label: lang.translate('address'),
              maxLines: 2,
              themeProvider: themeProvider,
            ),
            const SizedBox(height: 12),
            
            // State & Country
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _stateController,
                    label: lang.translate('state'),
                    themeProvider: themeProvider,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _countryController,
                    label: lang.translate('country'),
                    themeProvider: themeProvider,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _currencyController,
              label: lang.translate('currency_symbol'),
              themeProvider: themeProvider,
            ),
            const SizedBox(height: 16),
            
            // Date Selection (Vertical on small screen)
            if (isMobile) ...[
              _buildDatePickerTile(
                label: lang.translate('financial_year'),
                date: _fyFrom,
                onTap: () => _selectDate(context, true),
                themeProvider: themeProvider,
              ),
              const SizedBox(height: 12),
              _buildDatePickerTile(
                label: lang.translate('books_beginning'),
                date: _booksFrom,
                onTap: () => _selectDate(context, false),
                themeProvider: themeProvider,
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: _buildDatePickerTile(
                      label: lang.translate('financial_year'),
                      date: _fyFrom,
                      onTap: () => _selectDate(context, true),
                      themeProvider: themeProvider,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDatePickerTile(
                      label: lang.translate('books_beginning'),
                      date: _booksFrom,
                      onTap: () => _selectDate(context, false),
                      themeProvider: themeProvider,
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  onTap: () {
                    setState(() {
                      _isCreating = false;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                      lang.translate('cancel'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: themeProvider.textSecondary, fontSize: 13),
                    ),
                  ),
                ),
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  surfaceColor: isRetro ? null : themeProvider.accentColor,
                  onTap: _submitForm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Text(
                      lang.translate('accept'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: isRetro ? themeProvider.textPrimary : Colors.black,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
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
          maxLines: maxLines,
          validator: validator,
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

  Widget _buildDatePickerTile({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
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
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: themeProvider.bgSecondary,
              border: Border.all(color: themeProvider.borderPrimary, width: isRetro ? 1.5 : 1),
              borderRadius: isRetro ? BorderRadius.zero : BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd-MMM-yyyy').format(date),
                  style: TextStyle(color: themeProvider.textPrimary, fontSize: 13),
                ),
                Icon(Icons.calendar_today_outlined, size: 14, color: themeProvider.accentColor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
