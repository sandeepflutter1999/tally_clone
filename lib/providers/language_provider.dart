import 'package:flutter/material.dart';

enum AppLanguage { english, hindi, punjabi }

extension AppLanguageExtension on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.hindi:
        return 'hi';
      case AppLanguage.punjabi:
        return 'pa';
    }
  }

  String get displayName {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.hindi:
        return 'हिन्दी (Hindi)';
      case AppLanguage.punjabi:
        return 'ਪੰਜਾਬੀ (Punjabi)';
    }
  }
}

class LanguageProvider extends ChangeNotifier {
  AppLanguage _currentLanguage = AppLanguage.english;

  AppLanguage get currentLanguage => _currentLanguage;

  void changeLanguage(AppLanguage lang) {
    _currentLanguage = lang;
    notifyListeners();
  }

  // Translate lookup function
  String translate(String key) {
    if (_translations[key] == null) return key;
    return _translations[key]![_currentLanguage] ?? key;
  }

  // Translation Dictionary
  static const Map<String, Map<AppLanguage, String>> _translations = {
    // Gateway of Raftar
    'gateway_title': {
      AppLanguage.english: 'Gateway of Raftar',
      AppLanguage.hindi: 'रफ़्तार का गेटवे',
      AppLanguage.punjabi: 'ਰਫ਼ਤਾਰ ਦਾ ਗੇਟਵੇ',
    },
    'company_info': {
      AppLanguage.english: 'COMPANY INFO',
      AppLanguage.hindi: 'कंपनी जानकारी',
      AppLanguage.punjabi: 'ਕੰਪਨੀ ਦੀ ਜਾਣਕਾਰੀ',
    },
    'select_company': {
      AppLanguage.english: 'Select Company',
      AppLanguage.hindi: 'कंपनी चुनें',
      AppLanguage.punjabi: 'ਕੰਪਨੀ ਚੁਣੋ',
    },
    'create_company': {
      AppLanguage.english: 'Create Company',
      AppLanguage.hindi: 'कंपनी बनाएं',
      AppLanguage.punjabi: 'ਕੰਪਨੀ ਬਣਾਓ',
    },
    'shut_company': {
      AppLanguage.english: 'Shut Company',
      AppLanguage.hindi: 'कंपनी बंद करें',
      AppLanguage.punjabi: 'ਕੰਪਨੀ ਬੰਦ ਕਰੋ',
    },
    'masters': {
      AppLanguage.english: 'MASTERS',
      AppLanguage.hindi: 'मास्टर्स (मुख्य)',
      AppLanguage.punjabi: 'ਮਾਸਟਰਸ (ਮੁੱਖ)',
    },
    'accounts_info': {
      AppLanguage.english: 'Accounts Info',
      AppLanguage.hindi: 'खाता सूचना',
      AppLanguage.punjabi: 'ਖਾਤਾ ਜਾਣਕਾਰੀ',
    },
    'transactions': {
      AppLanguage.english: 'TRANSACTIONS',
      AppLanguage.hindi: 'लेन-देन (ट्रांजैक्शन)',
      AppLanguage.punjabi: 'ਲੈਣ-ਦੇਣ (ਟ੍ਰਾਂਜੈਕਸ਼ਨ)',
    },
    'accounting_vouchers': {
      AppLanguage.english: 'Accounting Vouchers',
      AppLanguage.hindi: 'लेखा वाउचर',
      AppLanguage.punjabi: 'ਲੇਖਾ ਵਾਊਚਰ',
    },
    'reports': {
      AppLanguage.english: 'REPORTS',
      AppLanguage.hindi: 'रिपोर्ट्स (विवरण)',
      AppLanguage.punjabi: 'ਰਿਪੋਰਟਾਂ (ਵੇਰਵਾ)',
    },
    'trial_balance': {
      AppLanguage.english: 'Trial Balance',
      AppLanguage.hindi: 'तलपट (ट्रायल बैलेंस)',
      AppLanguage.punjabi: 'ਟਰਾਇਲ ਬੈਲੇਂਸ',
    },
    'balance_sheet': {
      AppLanguage.english: 'Balance Sheet',
      AppLanguage.hindi: 'तुलन पत्र (बैलेंस शीट)',
      AppLanguage.punjabi: 'ਬੈਲੇਂਸ ਸ਼ੀਟ',
    },
    'profit_loss': {
      AppLanguage.english: 'Profit & Loss A/c',
      AppLanguage.hindi: 'लाभ और हानि खाता',
      AppLanguage.punjabi: 'ਲਾਭ ਅਤੇ ਹਾਨੀ ਖਾਤਾ',
    },
    'day_book': {
      AppLanguage.english: 'Day Book',
      AppLanguage.hindi: 'रोजनामचा (डे बुक)',
      AppLanguage.punjabi: 'ਡੇ ਬੁੱਕ',
    },
    'ratio_analysis': {
      AppLanguage.english: 'Ratio Analysis',
      AppLanguage.hindi: 'अनुपात विश्लेषण',
      AppLanguage.punjabi: 'ਅਨੁਪਾਤ ਵਿਸ਼ਲੇਸ਼ਣ',
    },
    'ledger_book': {
      AppLanguage.english: 'Ledger Book',
      AppLanguage.hindi: 'खाता बही (लेजर बुक)',
      AppLanguage.punjabi: 'ਖਾਤਾ ਬਹੀ (ਲੇਜਰ ਬੁੱਕ)',
    },
    'system': {
      AppLanguage.english: 'SYSTEM',
      AppLanguage.hindi: 'प्रणाली (सिस्टम)',
      AppLanguage.punjabi: 'ਸਿਸਟਮ',
    },

    // Form Labels
    'name': {
      AppLanguage.english: 'Name',
      AppLanguage.hindi: 'नाम',
      AppLanguage.punjabi: 'ਨਾਮ',
    },
    'alias': {
      AppLanguage.english: 'Alias',
      AppLanguage.hindi: 'उपनाम (उर्फ)',
      AppLanguage.punjabi: 'ਉਪਨਾਮ (ਉਰਫ)',
    },
    'under_group': {
      AppLanguage.english: 'Under (Group)',
      AppLanguage.hindi: 'समूह के अधीन (ग्रुप)',
      AppLanguage.punjabi: 'ਗਰੁੱਪ ਦੇ ਅਧੀਨ',
    },
    'opening_balance': {
      AppLanguage.english: 'Opening Balance',
      AppLanguage.hindi: 'प्रारंभिक शेष (ओपनिंग बैलेंस)',
      AppLanguage.punjabi: 'ਸ਼ੁਰੂਆਤੀ ਬਾਕੀ (ਓਪਨਿੰਗ ਬੈਲੇਂਸ)',
    },
    'currency_symbol': {
      AppLanguage.english: 'Currency Symbol',
      AppLanguage.hindi: 'मुद्रा चिह्न',
      AppLanguage.punjabi: 'ਕਰੰਸੀ ਨਿਸ਼ਾਨ',
    },
    'state': {
      AppLanguage.english: 'State',
      AppLanguage.hindi: 'राज्य',
      AppLanguage.punjabi: 'ਰਾਜ',
    },
    'country': {
      AppLanguage.english: 'Country',
      AppLanguage.hindi: 'देश',
      AppLanguage.punjabi: 'ਦੇਸ਼',
    },
    'mailing_name': {
      AppLanguage.english: 'Mailing Name',
      AppLanguage.hindi: 'डाक का नाम',
      AppLanguage.punjabi: 'ਡਾਕ ਦਾ ਨਾਮ',
    },
    'address': {
      AppLanguage.english: 'Address',
      AppLanguage.hindi: 'पता',
      AppLanguage.punjabi: 'ਪਤਾ',
    },
    'financial_year': {
      AppLanguage.english: 'Financial Year From',
      AppLanguage.hindi: 'वित्तीय वर्ष से',
      AppLanguage.punjabi: 'ਵਿੱਤੀ ਸਾਲ ਤੋਂ',
    },
    'books_beginning': {
      AppLanguage.english: 'Books Beginning From',
      AppLanguage.hindi: 'पुस्तकों की शुरुआत से',
      AppLanguage.punjabi: 'ਖਾਤਿਆਂ ਦੀ ਸ਼ੁਰੂਆਤ ਤੋਂ',
    },

    // Action buttons
    'accept': {
      AppLanguage.english: 'ACCEPT (Enter)',
      AppLanguage.hindi: 'स्वीकार करें (Enter)',
      AppLanguage.punjabi: 'ਸਵੀਕਾਰ ਕਰੋ (Enter)',
    },
    'cancel': {
      AppLanguage.english: 'CANCEL (Esc)',
      AppLanguage.hindi: 'रद्द करें (Esc)',
      AppLanguage.punjabi: 'ਰੱਦ ਕਰੋ (Esc)',
    },
    'reset': {
      AppLanguage.english: 'Reset',
      AppLanguage.hindi: 'पुनर्स्थापित करें',
      AppLanguage.punjabi: 'ਰੀਸੈਟ',
    },
    'delete': {
      AppLanguage.english: 'Delete',
      AppLanguage.hindi: 'हटाएं (डिलीट)',
      AppLanguage.punjabi: 'ਮਿਟਾਓ (ਡੀਲੀਟ)',
    },
    'create': {
      AppLanguage.english: 'Create',
      AppLanguage.hindi: 'बनाएं',
      AppLanguage.punjabi: 'ਬਣਾਓ',
    },
    'alter': {
      AppLanguage.english: 'Alter',
      AppLanguage.hindi: 'संशोधन करें',
      AppLanguage.punjabi: 'ਬਦਲੋ',
    },
    'theme': {
      AppLanguage.english: 'THEME',
      AppLanguage.hindi: 'थीम',
      AppLanguage.punjabi: 'ਥੀਮ',
    },
    'language': {
      AppLanguage.english: 'LANGUAGE',
      AppLanguage.hindi: 'भाषा',
      AppLanguage.punjabi: 'ਭਾਸ਼ਾ',
    },

    // Voucher entry
    'voucher_creation': {
      AppLanguage.english: 'VOUCHER CREATION',
      AppLanguage.hindi: 'वाउचर प्रविष्टि (क्रिएशन)',
      AppLanguage.punjabi: 'ਵਾਊਚਰ ਐਂਟਰੀ (ਬਣਾਉਣਾ)',
    },
    'particulars': {
      AppLanguage.english: 'Particulars',
      AppLanguage.hindi: 'विवरण (पर्टिकुलर्स)',
      AppLanguage.punjabi: 'ਵੇਰਵਾ (ਪਰਟੀਕੁਲਰਸ)',
    },
    'debit_label': {
      AppLanguage.english: 'Debit',
      AppLanguage.hindi: 'नाम (डेबिट)',
      AppLanguage.punjabi: 'ਨਾਮ (ਡੇਬਿਟ)',
    },
    'credit_label': {
      AppLanguage.english: 'Credit',
      AppLanguage.hindi: 'जमा (क्रेडिट)',
      AppLanguage.punjabi: 'ਜਮਾਂ (ਕ੍ਰੈਡਿਟ)',
    },
    'narration_label': {
      AppLanguage.english: 'Narration:',
      AppLanguage.hindi: 'नरेशन (स्पष्टीकरण):',
      AppLanguage.punjabi: 'ਨਰੇਸ਼ਨ (ਵੇਰਵਾ):',
    },
    'unbalanced': {
      AppLanguage.english: 'Unbalanced by',
      AppLanguage.hindi: 'असंतुलित राशि',
      AppLanguage.punjabi: 'ਗੈਰ-ਸੰਤੁਲਿਤ',
    },
    'balanced': {
      AppLanguage.english: 'Double-Entry Balanced',
      AppLanguage.hindi: 'दोहरी प्रविष्टि संतुलित',
      AppLanguage.punjabi: 'ਡਬਲ-ਐਂਟਰੀ ਸੰਤੁਲਿਤ',
    },
    'add_row': {
      AppLanguage.english: 'Add Row',
      AppLanguage.hindi: 'पंक्ति जोड़ें',
      AppLanguage.punjabi: 'ਲਾਈਨ ਜੋੜੋ',
    },
    'save_voucher': {
      AppLanguage.english: 'Save Voucher',
      AppLanguage.hindi: 'वाउचर सहेजें',
      AppLanguage.punjabi: 'ਵਾਊਚਰ ਸੰਭਾਲੋ',
    },

    // Left pane details
    'current_period': {
      AppLanguage.english: 'CURRENT PERIOD',
      AppLanguage.hindi: 'वर्तमान अवधि',
      AppLanguage.punjabi: 'ਮੌਜੂਦਾ ਮਿਆਦ',
    },
    'current_date': {
      AppLanguage.english: 'CURRENT DATE',
      AppLanguage.hindi: 'वर्तमान तिथि',
      AppLanguage.punjabi: 'ਮੌਜੂਦਾ ਤਾਰੀਖ',
    },
    'active_companies': {
      AppLanguage.english: 'LIST OF ACTIVE COMPANIES',
      AppLanguage.hindi: 'सक्रिय कंपनियों की सूची',
      AppLanguage.punjabi: 'ਚਾਲੂ ਕੰਪਨੀਆਂ ਦੀ ਸੂਚੀ',
    },
    'last_entry': {
      AppLanguage.english: 'Last Entry Date:',
      AppLanguage.hindi: 'अंतिम प्रविष्टि तिथि:',
      AppLanguage.punjabi: 'ਆਖਰੀ ਐਂਟਰੀ ਤਾਰੀਖ:',
    },
    'total_transactions': {
      AppLanguage.english: 'Total Transactions:',
      AppLanguage.hindi: 'कुल लेनदेन:',
      AppLanguage.punjabi: 'ਕੁੱਲ ਲੈਣ-ਦੇਣ:',
    },
    'quick_stats': {
      AppLanguage.english: 'Quick Financial Stats',
      AppLanguage.hindi: 'त्वरित वित्तीय स्थिति',
      AppLanguage.punjabi: 'ਵਿੱਤੀ ਸਥਿਤੀ ਸੰਖੇਪ',
    },
    'net_profit': {
      AppLanguage.english: 'Net Profit:',
      AppLanguage.hindi: 'शुद्ध लाभ:',
      AppLanguage.punjabi: 'ਕੁੱਲ ਮੁਨਾਫਾ:',
    },
    'total_assets': {
      AppLanguage.english: 'Total Assets:',
      AppLanguage.hindi: 'कुल संपत्ति:',
      AppLanguage.punjabi: 'ਕੁੱਲ ਸੰਪਤੀ:',
    },

    // Directory Lists
    'list_ledgers': {
      AppLanguage.english: 'LIST OF LEDGERS',
      AppLanguage.hindi: 'खातों की सूची',
      AppLanguage.punjabi: 'ਖਾਤਿਆਂ ਦੀ ਸੂਚੀ',
    },
    'create_ledger': {
      AppLanguage.english: 'Create Ledger',
      AppLanguage.hindi: 'खाता (लेजर) बनाएं',
      AppLanguage.punjabi: 'ਖਾਤਾ ਬਣਾਓ',
    },
    'alter_ledger': {
      AppLanguage.english: 'Alter Ledger',
      AppLanguage.hindi: 'खाता संशोधित करें',
      AppLanguage.punjabi: 'ਖਾਤਾ ਬਦਲੋ',
    },
  };
}
