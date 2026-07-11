class Company {
  final String id;
  final String name;
  final String mailingName;
  final String address;
  final String state;
  final String country;
  final DateTime financialYearFrom;
  final DateTime booksBeginningFrom;
  final String currencySymbol;

  Company({
    required this.id,
    required this.name,
    required this.mailingName,
    required this.address,
    required this.state,
    required this.country,
    required this.financialYearFrom,
    required this.booksBeginningFrom,
    required this.currencySymbol,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mailingName': mailingName,
      'address': address,
      'state': state,
      'country': country,
      'financialYearFrom': financialYearFrom.toIso8601String(),
      'booksBeginningFrom': booksBeginningFrom.toIso8601String(),
      'currencySymbol': currencySymbol,
    };
  }

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'],
      name: json['name'],
      mailingName: json['mailingName'] ?? '',
      address: json['address'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      financialYearFrom: DateTime.parse(json['financialYearFrom']),
      booksBeginningFrom: DateTime.parse(json['booksBeginningFrom']),
      currencySymbol: json['currencySymbol'] ?? '₹',
    );
  }
}
