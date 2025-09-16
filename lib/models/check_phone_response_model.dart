class CheckPhoneModel {
  final int id;
  final int operatorId;
  final String name;
  final bool bundle;
  final bool data;
  final bool pin;
  final bool comboProduct;
  final bool supportsLocalAmounts;
  final bool supportsGeographicalRechargePlans;
  final String denominationType;
  final String senderCurrencyCode;
  final String senderCurrencySymbol;
  final String destinationCurrencyCode;
  final String destinationCurrencySymbol;
  final num commission;
  final num internationalDiscount;
  final num localDiscount;
  final num? mostPopularAmount;
  final num? mostPopularLocalAmount;
  final num? minAmount;
  final num? maxAmount;
  final num? localMinAmount;
  final num? localMaxAmount;
  final CheckPhoneCountryModel country;
  final Fx fx;
  final List<String> logoUrls;
  final List<num> fixedAmounts;
  final List<dynamic> fixedAmountsDescriptions;
  final List<dynamic> localFixedAmounts;
  final List<dynamic> localFixedAmountsDescriptions;
  final List<dynamic> suggestedAmounts;
  final List<dynamic> suggestedAmountsMap;
  final Fees fees;
  final List<dynamic> geographicalRechargePlans;
  final List<dynamic> promotions;
  final String status;

  CheckPhoneModel({
    required this.id,
    required this.operatorId,
    required this.name,
    required this.bundle,
    required this.data,
    required this.pin,
    required this.comboProduct,
    required this.supportsLocalAmounts,
    required this.supportsGeographicalRechargePlans,
    required this.denominationType,
    required this.senderCurrencyCode,
    required this.senderCurrencySymbol,
    required this.destinationCurrencyCode,
    required this.destinationCurrencySymbol,
    required this.commission,
    required this.internationalDiscount,
    required this.localDiscount,
    required this.mostPopularAmount,
    required this.mostPopularLocalAmount,
    required this.minAmount,
    required this.maxAmount,
    required this.localMinAmount,
    required this.localMaxAmount,
    required this.country,
    required this.fx,
    required this.logoUrls,
    required this.fixedAmounts,
    required this.fixedAmountsDescriptions,
    required this.localFixedAmounts,
    required this.localFixedAmountsDescriptions,
    required this.suggestedAmounts,
    required this.suggestedAmountsMap,
    required this.fees,
    required this.geographicalRechargePlans,
    required this.promotions,
    required this.status,
  });

  factory CheckPhoneModel.fromJson(Map<String, dynamic> json) {
    return CheckPhoneModel(
      id: json['id'],
      operatorId: json['operatorId'],
      name: json['name'],
      bundle: json['bundle'],
      data: json['data'],
      pin: json['pin'],
      comboProduct: json['comboProduct'],
      supportsLocalAmounts: json['supportsLocalAmounts'],
      supportsGeographicalRechargePlans:
          json['supportsGeographicalRechargePlans'],
      denominationType: json['denominationType'],
      senderCurrencyCode: json['senderCurrencyCode'],
      senderCurrencySymbol: json['senderCurrencySymbol'],
      destinationCurrencyCode: json['destinationCurrencyCode'],
      destinationCurrencySymbol: json['destinationCurrencySymbol'],
      commission: json['commission'],
      internationalDiscount: json['internationalDiscount'],
      localDiscount: json['localDiscount'],
      mostPopularAmount: json['mostPopularAmount'],
      mostPopularLocalAmount: json['mostPopularLocalAmount'],
      minAmount: json['minAmount'],
      maxAmount: json['maxAmount'],
      localMinAmount: json['localMinAmount'],
      localMaxAmount: json['localMaxAmount'],
      country: CheckPhoneCountryModel.fromJson(json['country']),
      fx: Fx.fromJson(json['fx']),
      logoUrls: List<String>.from(json['logoUrls']),
      fixedAmounts: List<num>.from(json['fixedAmounts']),
      // fixedAmountsDescriptions: json['fixedAmountsDescriptions'] ?? [],
      fixedAmountsDescriptions: [],
      localFixedAmounts: json['localFixedAmounts'],
      // localFixedAmountsDescriptions: json['localFixedAmountsDescriptions'],
      localFixedAmountsDescriptions: [],
      suggestedAmounts: json['suggestedAmounts'],
      // suggestedAmountsMap: json['suggestedAmountsMap'],
      suggestedAmountsMap: [],
      fees: Fees.fromJson(json['fees']),
      geographicalRechargePlans: json['geographicalRechargePlans'],
      promotions: json['promotions'],
      status: json['status'],
    );
  }
}

class CheckPhoneCountryModel {
  final String isoName;
  final String name;

  CheckPhoneCountryModel({
    required this.isoName,
    required this.name,
  });

  factory CheckPhoneCountryModel.fromJson(Map<String, dynamic> json) {
    return CheckPhoneCountryModel(
      isoName: json['isoName'],
      name: json['name'],
    );
  }
}

class Fx {
  final num rate;
  final String currencyCode;

  Fx({
    required this.rate,
    required this.currencyCode,
  });

  factory Fx.fromJson(Map<String, dynamic> json) {
    return Fx(
      rate: json['rate'],
      currencyCode: json['currencyCode'],
    );
  }
}

class Fees {
  final num international;
  final num local;
  final num localPercentage;
  final num internationalPercentage;

  Fees({
    required this.international,
    required this.local,
    required this.localPercentage,
    required this.internationalPercentage,
  });

  factory Fees.fromJson(Map<String, dynamic> json) {
    return Fees(
      international: json['international'],
      local: json['local'],
      localPercentage: json['localPercentage'],
      internationalPercentage: json['internationalPercentage'],
    );
  }
}
