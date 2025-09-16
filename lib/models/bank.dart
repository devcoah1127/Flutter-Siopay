class Bank {
  final String name;
  final String code;
  final String country;

  @override
  bool operator ==(Object other) =>
      other is Bank && other.name == name && other.code == code;

  @override
  int get hashCode => Object.hash(name, code);

  Bank({required this.name, required this.code, required this.country});

  factory Bank.fromJson(Map<String, dynamic> jsn) => Bank(
      name: jsn['bank_name'],
      code: jsn['bank_code'],
      country: jsn['country_code']);
}
