class ExchangeRateResponse {
  final bool success;
  final String data;
  final String data1;
  final List<Network> networks;
  final MultipleRate multipleRate;
  final String phoneCode;

  ExchangeRateResponse({
    required this.success,
    required this.data,
    required this.data1,
    required this.networks,
    required this.multipleRate,
    required this.phoneCode,
  });

  factory ExchangeRateResponse.fromJson(Map<String, dynamic> json) {
    return ExchangeRateResponse(
      success: json['success'] ?? false,
      data: json['data'] ?? '',
      data1: json['data1'] ?? '',
      networks: (json['networks'] as List?)
              ?.map((e) => Network.fromJson(e))
              .toList() ??
          [],
      multipleRate: MultipleRate.fromJson(json['multiple_rate'] ?? {}),
      phoneCode: json['phone_code'] ?? '',
    );
  }
}

class Network {
  final int id;
  final String name;
  final String sCountry;
  final String rxCountry;
  final String sCurrency;
  final String rxCurrency;
  final num exRate;
  final String calc;
  final num commission;
  final num minAmt;
  final num maxAmt;
  final num calculatedAmount;
  final int status;
  final BankName? bankName;

  Network({
    required this.id,
    required this.name,
    required this.sCountry,
    required this.rxCountry,
    required this.sCurrency,
    required this.rxCurrency,
    required this.exRate,
    required this.calc,
    required this.commission,
    required this.minAmt,
    required this.maxAmt,
    required this.calculatedAmount,
    required this.status,
    this.bankName,
  });

  factory Network.fromJson(Map<String, dynamic> json) {
    return Network(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      sCountry: json['s_country'] ?? '',
      rxCountry: json['rx_country'] ?? '',
      sCurrency: json['s_currency'] ?? '',
      rxCurrency: json['rx_currency'] ?? '',
      exRate: json['ex_rate'] ?? 0,
      calc: json['calc'] ?? '',
      commission: json['commision'] ?? 0,
      minAmt: json['min_amt'] ?? 0,
      maxAmt: json['max_amt'] ?? 0,
      calculatedAmount: json['calculated_amount'] ?? 0,
      status: json['status'] ?? 0,
      bankName: json['bank_name'] == null
          ? null
          : BankName.fromJson(json['bank_name']),
    );
  }
}

class BankName {
  final int id;
  final String refId;
  final String type;
  final String provider;
  final int otcPermitted;
  final int isDefault;

  BankName({
    required this.id,
    required this.refId,
    required this.type,
    required this.provider,
    required this.otcPermitted,
    required this.isDefault,
  });

  factory BankName.fromJson(Map<String, dynamic> json) {
    return BankName(
      id: json['id'] ?? 0,
      refId: json['ref_id'] ?? '',
      type: json['type'] ?? '',
      provider: json['provider'] ?? '',
      otcPermitted: json['otc_permitted'] ?? 0,
      isDefault: json['is_default'] ?? 0,
    );
  }
}

class MultipleRate {
  final int id;
  final String originCountryId;
  final num originAmount;
  final String originCurrency;
  final String destinationCountryId;
  final num destinationAmount;
  final String destinationCurrency;
  final int paymentMethod;

  MultipleRate({
    required this.id,
    required this.originCountryId,
    required this.originAmount,
    required this.originCurrency,
    required this.destinationCountryId,
    required this.destinationAmount,
    required this.destinationCurrency,
    required this.paymentMethod,
  });

  factory MultipleRate.fromJson(Map<String, dynamic> json) {
    return MultipleRate(
      id: json['id'] ?? 0,
      originCountryId: json['origin_country_id'] ?? '',
      originAmount: json['origin_amount'] ?? 0,
      originCurrency: json['origin_currency'] ?? '',
      destinationCountryId: json['destination_country_id'] ?? '',
      destinationAmount: json['destination_amount'] ?? 0,
      destinationCurrency: json['destination_currency'] ?? '',
      paymentMethod: json['payment_method'] ?? 0,
    );
  }
}
