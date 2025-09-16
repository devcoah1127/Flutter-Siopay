class ProductResponse {
  List<Products>? products;
  String? operator;
  String? countryCode;
  String? countryIsoCode;

  ProductResponse(
      {this.products, this.operator, this.countryCode, this.countryIsoCode});

  ProductResponse.fromJson(Map<String, dynamic> json) {
    if (json['products'] != null) {
      products = <Products>[];
      for (var v in json['products']) {
        try {
          products!.add(Products.fromJson(v));
        } catch (e) {}
      }
    }
    operator = json['operator'];
    countryCode = json['country_code'];
    countryIsoCode = json['country_iso_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (products != null) {
      // data['products'] = products!.map((v) => v.toJson()).toList();
    }
    data['operator'] = operator;
    data['country_code'] = countryCode;
    data['country_iso_code'] = countryIsoCode;
    return data;
  }
}

class Products {
  List<String>? availabilityZones;
  List<Benefits>? benefits;
  String? description;
  Destination? destination;
  int? id;
  String? name;
  Operator? operator;
  Prices? prices;
  Rates? rates;
  List<List>? requiredCreditPartyIdentifierFields;
  Service? service;
  Source? source;
  List<String>? tags;
  String? type;
  Validity? validity;

  Products(
      {this.availabilityZones,
      this.benefits,
      this.description,
      this.destination,
      this.id,
      this.name,
      this.operator,
      this.prices,
      this.rates,
      this.requiredCreditPartyIdentifierFields,
      this.service,
      this.source,
      this.tags,
      this.type,
      this.validity});

  Products.fromJson(Map<String, dynamic> json) {
    availabilityZones = json['availability_zones'].cast<String>();
    if (json['benefits'] != null) {
      benefits = <Benefits>[];
      json['benefits'].forEach((v) {
        benefits!.add(Benefits.fromJson(v));
      });
    }
    description = json['description'];
    destination = json['destination'] != null
        ? Destination.fromJson(json['destination'])
        : null;
    id = json['id'];
    name = json['name'];
    operator =
        json['operator'] != null ? Operator.fromJson(json['operator']) : null;
    prices = json['prices'] != null ? Prices.fromJson(json['prices']) : null;
    rates = json['rates'] != null ? Rates.fromJson(json['rates']) : null;

    service =
        json['service'] != null ? Service.fromJson(json['service']) : null;
    source = json['source'] != null ? Source.fromJson(json['source']) : null;
    tags = json['tags'].cast<String>();
    type = json['type'];
    validity =
        json['validity'] != null ? Validity.fromJson(json['validity']) : null;
  }
}

class Benefits {
  void additionalInformation;
  Amount? amount;
  String? type;
  String? unit;
  String? unitType;

  Benefits(
      {this.additionalInformation,
      this.amount,
      this.type,
      this.unit,
      this.unitType});

  Benefits.fromJson(Map<String, dynamic> json) {
    additionalInformation = json['additional_information'];
    amount = json['amount'] != null ? Amount.fromJson(json['amount']) : null;
    type = json['type'];
    unit = json['unit'];
    unitType = json['unit_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // data['additional_information'] = additionalInformation;
    if (amount != null) {
      data['amount'] = amount!.toJson();
    }
    data['type'] = type;
    data['unit'] = unit;
    data['unit_type'] = unitType;
    return data;
  }
}

class Amount {
  double? base;
  int? promotionBonus;
  double? totalExcludingTax;
  double? totalIncludingTax;

  Amount(
      {this.base,
      this.promotionBonus,
      this.totalExcludingTax,
      this.totalIncludingTax});

  Amount.fromJson(Map<String, dynamic> json) {
    base = (json['base'] != null) ? (json['base'] as num).toDouble() : null;
    promotionBonus = json['promotion_bonus'] != null
        ? (json['promotion_bonus'] as num).toInt()
        : null;
    totalExcludingTax = (json['total_excluding_tax'] != null)
        ? (json['total_excluding_tax'] as num).toDouble()
        : null;

    totalIncludingTax = json['total_including_tax'] != null
        ? (json['total_including_tax'] as num).toDouble()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['base'] = base;
    data['promotion_bonus'] = promotionBonus;
    data['total_excluding_tax'] = totalExcludingTax;
    data['total_including_tax'] = totalIncludingTax;
    return data;
  }
}

class Destination {
  int? amount;
  String? unit;
  String? unitType;

  Destination({this.amount, this.unit, this.unitType});

  Destination.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    unit = json['unit'];
    unitType = json['unit_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['unit'] = unit;
    data['unit_type'] = unitType;
    return data;
  }
}

class Operator {
  Country? country;
  int? id;
  String? name;
  void regions;

  Operator({this.country, this.id, this.name, this.regions});

  Operator.fromJson(Map<String, dynamic> json) {
    country =
        json['country'] != null ? Country.fromJson(json['country']) : null;
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (country != null) {
      data['country'] = country!.toJson();
    }
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Country {
  String? isoCode;
  String? name;
  List<Regions>? regions;

  Country({this.isoCode, this.name, this.regions});

  Country.fromJson(Map<String, dynamic> json) {
    isoCode = json['iso_code'];
    name = json['name'];
    if (json['regions'] != null) {
      regions = <Regions>[];
      json['regions'].forEach((v) {
        regions!.add(Regions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['iso_code'] = isoCode;
    data['name'] = name;
    if (regions != null) {
      data['regions'] = regions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Regions {
  String? code;
  String? name;

  Regions({this.code, this.name});

  Regions.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    data['name'] = name;
    return data;
  }
}

class Prices {
  Retail? retail;
  Retail? wholesale;

  Prices({this.retail, this.wholesale});

  Prices.fromJson(Map<String, dynamic> json) {
    retail = json['retail'] != null ? Retail.fromJson(json['retail']) : null;
    wholesale =
        json['wholesale'] != null ? Retail.fromJson(json['wholesale']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (retail != null) {
      data['retail'] = retail!.toJson();
    }
    if (wholesale != null) {
      data['wholesale'] = wholesale!.toJson();
    }
    return data;
  }
}

class Retail {
  double? amount;
  int? fee;
  String? unit;
  String? unitType;

  Retail({this.amount, this.fee, this.unit, this.unitType});

  Retail.fromJson(Map<String, dynamic> json) {
    amount = json['amount'] != null ? (json['amount'] as num).toDouble() : null;
    fee = json['fee'] != null ? (json['fee'] as num).toInt() : null;
    unit = json['unit'];
    unitType = json['unit_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['fee'] = fee;
    data['unit'] = unit;
    data['unit_type'] = unitType;
    return data;
  }
}

class Rates {
  double? base;
  double? retail;
  double? wholesale;

  Rates({this.base, this.retail, this.wholesale});

  Rates.fromJson(Map<String, dynamic> json) {
    base = json['base'] != null ? (json['base'] as num).toDouble() : null;
    retail = json['retail'] != null ? (json['retail'] as num).toDouble() : null;
    wholesale = json['wholesale'] != null
        ? (json['wholesale'] as num).toDouble()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['base'] = base;
    data['retail'] = retail;
    data['wholesale'] = wholesale;
    return data;
  }
}

class Service {
  int? id;
  String? name;
  Subservice? subservice;

  Service({this.id, this.name, this.subservice});

  Service.fromJson(Map<String, dynamic> json) {
    id = json['id'] != null ? (json['id'] as num).toInt() : null;
    name = json['name'];
    subservice = json['subservice'] != null
        ? Subservice.fromJson(json['subservice'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (subservice != null) {
      data['subservice'] = subservice!.toJson();
    }
    return data;
  }
}

class Subservice {
  int? id;
  String? name;

  Subservice({this.id, this.name});

  Subservice.fromJson(Map<String, dynamic> json) {
    id = json['id'] != null ? (json['id'] as num).toInt() : null;
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Source {
  double? amount;
  String? unit;
  String? unitType;

  Source({this.amount, this.unit, this.unitType});

  Source.fromJson(Map<String, dynamic> json) {
    amount = json['amount'] != null ? (json['amount'] as num).toDouble() : null;
    unit = json['unit'] != null ? (json['unit']).toString() : null;
    unitType = json['unit_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['unit'] = unit;
    data['unit_type'] = unitType;
    return data;
  }
}

class Validity {
  int? quantity;
  String? unit;

  Validity({this.quantity, this.unit});

  Validity.fromJson(Map<String, dynamic> json) {
    quantity =
        json['quantity'] != null ? (json['quantity'] as num).toInt() : null;
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['quantity'] = quantity;
    data['unit'] = unit;
    return data;
  }
}
