import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/accounting_provider.dart';
import 'providers/language_provider.dart';
import 'themes/app_theme.dart';
import 'views/company/company_screen.dart';
import 'views/gateway/gateway_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AccountingProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const RaftarApp(),
    ),
  );
}

class RaftarApp extends StatelessWidget {
  const RaftarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final accountingProvider = Provider.of<AccountingProvider>(context);

    return MaterialApp(
      title: 'Raftar ERP 9',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.getThemeData(),
      // Show Company Selection/Creation if no active company, else Raftar Gateway Dashboard
      home: accountingProvider.activeCompany == null
          ? const CompanyScreen()
          : const GatewayScreen(),
    );
  }
}
