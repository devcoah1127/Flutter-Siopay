import 'dart:convert';

class ServiceModel {
  final int id;
  final String randCode;
  final String name;
  final int status;
  final String logo;
  final String serviceCharges;
  final String url;
  final String createdAt;
  final String updatedAt;
  final int subServiceId;
  final List<ServiceCountryUrl> serviceCountryUrls;

  ServiceModel({
    required this.id,
    required this.randCode,
    required this.name,
    required this.status,
    required this.logo,
    required this.serviceCharges,
    required this.url,
    required this.createdAt,
    required this.updatedAt,
    required this.subServiceId,
    required this.serviceCountryUrls,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      randCode: json['rand_code'],
      name: json['name'],
      status: json['status'],
      logo: json['logo'],
      serviceCharges: json['service_charges'] ?? '',
      url: json['url'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      subServiceId: json['sub_service_id'],
      serviceCountryUrls: json['service_country_urls'] != null
          ? List<ServiceCountryUrl>.from(
              json['service_country_urls']
                  .map((x) => ServiceCountryUrl.fromJson(x)),
            )
          : [],
    );
  }
}

class ServiceCountryUrl {
  final int id;
  final int serviceId;
  final int countryId;
  final int paymentGatewayId;
  final String serviceCountryUrl;
  final String createdAt;
  final String updatedAt;
  final CountryServiceModel country;

  ServiceCountryUrl({
    required this.id,
    required this.serviceId,
    required this.countryId,
    required this.paymentGatewayId,
    required this.serviceCountryUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.country,
  });

  factory ServiceCountryUrl.fromJson(Map<String, dynamic> json) {
    return ServiceCountryUrl(
      id: json['id'],
      serviceId: json['service_id'],
      countryId: json['country_id'],
      paymentGatewayId: json['payment_gateway_id'],
      serviceCountryUrl: json['service_countary_url'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      country: CountryServiceModel.fromJson(json['countary']),
    );
  }
}

class CountryServiceModel {
  int? id;
  String? name;
  String? iso3;
  String? iso2;
  String? phoneCode;
  String? capital;
  String? currencyString; // for string type
  List<CurrencyModel>? currencyList; // for list type
  String? currencySymbol;
  String? tld;
  String? nativeName;
  String? region;
  String? subregion;
  String? timezones;
  String? translations;
  String? latitude;
  String? longitude;
  String? emoji;
  String? emojiU;
  int? flag;
  String? wikiDataId;
  String? createdAt;
  String? updatedAt;
  int? isCountEu;
  int? isYellowCardSupported;

  CountryServiceModel({
    this.id,
    this.name,
    this.iso3,
    this.iso2,
    this.phoneCode,
    this.capital,
    this.currencyString,
    this.currencyList,
    this.currencySymbol,
    this.tld,
    this.nativeName,
    this.region,
    this.subregion,
    this.timezones,
    this.translations,
    this.latitude,
    this.longitude,
    this.emoji,
    this.emojiU,
    this.flag,
    this.wikiDataId,
    this.createdAt,
    this.updatedAt,
    this.isCountEu,
    this.isYellowCardSupported,
  });

  factory CountryServiceModel.fromJson(Map<String, dynamic> json) {
    final currencyData = json['currency'];

    List<CurrencyModel>? parsedCurrencyList;
    String? parsedCurrencyString;

    if (currencyData is List) {
      parsedCurrencyList = currencyData
          .map<CurrencyModel>((e) => CurrencyModel.fromJson(e))
          .toList();
    } else if (currencyData is String) {
      parsedCurrencyString = currencyData;
    }

    return CountryServiceModel(
      id: json['id'],
      name: json['name'],
      iso3: json['iso3'],
      iso2: json['iso2'],
      phoneCode: json['phonecode'],
      capital: json['capital'],
      currencyString: parsedCurrencyString,
      currencyList: parsedCurrencyList,
      currencySymbol: json['currency_symbol'],
      tld: json['tld'],
      nativeName: json['native'] ?? '',
      region: json['region'],
      subregion: json['subregion'],
      timezones: json['timezones'],
      translations: json['translations'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      emoji: json['emoji'],
      emojiU: json['emojiU'],
      flag: json['flag'],
      wikiDataId: json['wikiDataId'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      isCountEu: json['is_count_eu'],
      isYellowCardSupported: json['is_yellow_card_supported'],
    );
  }
}

class FeeDataModel {
  final Map<String, String> feeType;
  final List<CountryServiceModel> countries;

  FeeDataModel({
    required this.feeType,
    required this.countries,
  });

  factory FeeDataModel.fromJson(Map<String, dynamic> json) {
    return FeeDataModel(
      feeType: Map<String, String>.from(json['feeType']),
      countries: (json['countries'] as List<dynamic>)
          .map((e) => CountryServiceModel.fromJson(e))
          .toList(),
    );
  }
}

class CurrencyModel {
  final int id;
  final double destinationAmount;
  final String destinationCountryId;
  final String destinationCurrency;

  CurrencyModel({
    required this.id,
    required this.destinationAmount,
    required this.destinationCountryId,
    required this.destinationCurrency,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      id: json['id'],
      destinationAmount: (json['destination_amount'] as num).toDouble(),
      destinationCountryId: json['destination_country_id'],
      destinationCurrency: json['destination_currency'],
    );
  }
}

class CountryModel {
  bool? success;
  CountriesData? data;

  CountryModel({this.success, this.data});

  CountryModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? CountriesData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data?.toJson();
    }
    return data;
  }
}

class CountriesData {
  List<Countries>? countries;

  CountriesData({this.countries});

  CountriesData.fromJson(Map<String, dynamic> json) {
    if (json['countries'] != null) {
      countries = <Countries>[];
      json['countries'].forEach((v) {
        countries?.add(new Countries.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    if (this.countries != null) {
      data['countries'] = this.countries?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Countries {
  int? id;
  String? name;
  String? iso3;
  String? iso2;
  String? phonecode;
  String? emoji;
  String? currencyValue;

  List<Currency>? currency;
  List<States>? states;
  List<Cities>? city;

  Countries(
      {this.id,
      this.name,
      this.iso3,
      this.iso2,
      this.phonecode,
      this.emoji,
      this.currency,
      this.currencyValue,
      this.city,
      this.states});
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Countries && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
  Countries.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    iso3 = json['iso3'];
    iso2 = json['iso2'];
    phonecode = json['phonecode'];
    emoji = json['emoji'];
    currencyValue = json['currency'] is List<dynamic>
        ? null
        : json['currency'] is String
            ? json['currency']
            : null;

    if (json['currency'] != null) {
      var currencyData = json['currency'];

      if (currencyData is String) {
        currencyData = [];
      }

      currency = <Currency>[];
      currencyData.forEach((v) {
        currency!.add(Currency.fromJson(v));
      });
      // currency = <Currency>[];
      // json['currency'].forEach((v) {
      //   currency?.add(new Currency.fromJson(v));
      // });
    }
    if (json['cities'] != null) {
      city = <Cities>[];
      json['cities'].forEach((v) {
        city?.add(new Cities.fromJson(v));
      });
    }
    if (json['states'] != null) {
      states = <States>[];
      json['states'].forEach((v) {
        states?.add(States.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['iso3'] = this.iso3;
    data['iso2'] = this.iso2;
    data['phonecode'] = this.phonecode;
    data['emoji'] = this.emoji;
    data['currency'] = this.currencyValue;
    if (this.currency != null) {
      data['currency'] = this.currency?.map((v) => v.toJson()).toList();
    }
    if (this.states != null) {
      data['states'] = this.states?.map((v) => v.toJson()).toList();
    }
    if (this.city != null) {
      data['cities'] = this.city?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class States {
  int? id;
  String? name;
  int? countryId;

  States({this.id, this.name, this.countryId});

  States.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    countryId = json['country_id'];
    // if (json['city'] != null) {
    //   city = <Cities>[];
    //   json['city'].forEach((v) {
    //     city?.add(new Cities.fromJson(v));
    //   });
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['country_id'] = this.countryId;
    // if (this.city != null) {
    //   data['city'] = this.city?.map((v) => v.toJson()).toList();
    // }
    return data;
  }
}

class Cities {
  int? id;
  String? name;
  int? countryId;
  int? stateId;

  Cities({this.id, this.name, this.countryId, this.stateId});

  Cities.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    countryId = json['country_id'];
    stateId = json['state_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['country_id'] = this.countryId;
    data['state_id'] = this.stateId;

    return data;
  }
}

class Currency {
  int? id;
  var destinationAmount;
  String? destinationCountryId;
  String? destinationCurrency;

  Currency(
      {this.id,
      this.destinationAmount,
      this.destinationCountryId,
      this.destinationCurrency});

  Currency.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    destinationAmount = json['destination_amount'];
    destinationCountryId = json['destination_country_id'];
    destinationCurrency = json['destination_currency'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['destination_amount'] = this.destinationAmount;
    data['destination_country_id'] = this.destinationCountryId;
    data['destination_currency'] = this.destinationCurrency;
    return data;
  }
}
