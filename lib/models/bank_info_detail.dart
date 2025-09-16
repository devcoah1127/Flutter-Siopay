class BankModelDetail {
  final int id;
  final String bankName;
  final String iban;
  final String? routingNumber;
  final String? accountNumber;
  final int countryId;
  final int cityId;
  final int status;
  final DateTime createdAt;
  final DateTime updatedAt;
  String? bic;

  BankModelDetail(
      {required this.id,
      required this.bankName,
      required this.iban,
      this.routingNumber,
      this.accountNumber,
      required this.countryId,
      required this.cityId,
      required this.status,
      required this.createdAt,
      required this.updatedAt,
      this.bic});

  factory BankModelDetail.fromJson(Map<String, dynamic> json) {
    return BankModelDetail(
      id: json['id'],
      bankName: json['bank_name'],
      iban: json['iban'],
      routingNumber: json['routing_number'],
      accountNumber: json['account_number'],
      countryId: json['country_id'],
      cityId: json['city_id'],
      status: json['status'],
      bic: json['bic'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
