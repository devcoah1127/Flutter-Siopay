import 'package:siopay/models/beneficiary.dart';

class TransferMoneyResponse {
  final bool success;
  final String channel;
  final String rate;
  final String networks;
  final String countryFees;
  final String networkName;
  // final String html;
  final String fee;
  final BankData bankData;
  final HtmlData? htmlData;
  List<Beneficiary>? beneficiary;

  final Map<String, String> paymentType;

  // Default payment types map
  static const Map<String, String> defaultPaymentTypes = {
    'contanti': 'Contanti',
    'bonifico': 'Bonifico',
    'carta': 'Carta',
  };

  TransferMoneyResponse({
    required this.success,
    required this.channel,
    required this.rate,
    required this.networks,
    required this.countryFees,
    required this.networkName,
    this.beneficiary,
    // required this.html,
    required this.bankData,
    required this.paymentType,
    required this.fee,
    this.htmlData,
  });

  factory TransferMoneyResponse.fromJson(Map<String, dynamic> json) {
    return TransferMoneyResponse(
      success: json['success'],
      channel: json['channel'],
      rate: json['rate'],
      networks: json['networks'],
      countryFees: json['country_fees'],
      networkName: json['network_name'],
      // html: json['html'],
      fee: json['fee'],
      bankData: BankData.fromJson(json['bankData']),
      beneficiary: (json['beneficiary'] as List)
          .map((e) => Beneficiary.fromJson(e))
          .toList(),

      htmlData: json['html_data'] != null
          ? new HtmlData.fromJson(json['html_data'])
          : null,
      paymentType: json['paymentType'] != null
          ? Map<String, String>.from(json['paymentType'])
          : Map<String, String>.from(defaultPaymentTypes),
    );
  }
}

class HtmlData {
  String? sendAmount;
  String? fXRate;
  String? recieptAmount;
  String? fees;
  String? totalCollect;

  HtmlData(
      {this.sendAmount,
      this.fXRate,
      this.recieptAmount,
      this.fees,
      this.totalCollect});

  HtmlData.fromJson(Map<String, dynamic> json) {
    sendAmount = json['Send Amount'];
    fXRate = json['FX Rate'];
    recieptAmount = json['Reciept Amount'];
    fees = json['Fees'];
    totalCollect = json['Total Collect'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Send Amount'] = this.sendAmount;
    data['FX Rate'] = this.fXRate;
    data['Reciept Amount'] = this.recieptAmount;
    data['Fees'] = this.fees;
    data['Total Collect'] = this.totalCollect;
    return data;
  }
}

class BankData {
  final int id;
  final String refId;
  final String type;
  final String provider;
  final int otcPermitted;
  final int isDefault;
  final String createdAt;
  final String updatedAt;
  final List<BankField> fields;

  BankData({
    required this.id,
    required this.refId,
    required this.type,
    required this.provider,
    required this.otcPermitted,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
    required this.fields,
  });

  factory BankData.fromJson(Map<String, dynamic> json) {
    return BankData(
      id: json['id'],
      refId: json['ref_id'],
      type: json['type'],
      provider: json['provider'],
      otcPermitted: json['otc_permitted'],
      isDefault: json['is_default'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      fields:
          (json['fields'] as List).map((e) => BankField.fromJson(e)).toList(),
    );
  }
}

class BankField {
  final int id;
  final int bankId;
  final String fieldName;
  final String createdAt;
  final String updatedAt;
  final List<Validation> validations;

  BankField({
    required this.id,
    required this.bankId,
    required this.fieldName,
    required this.createdAt,
    required this.updatedAt,
    required this.validations,
  });

  factory BankField.fromJson(Map<String, dynamic> json) {
    return BankField(
      id: json['id'],
      bankId: json['bank_id'],
      fieldName: json['field_name'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      validations: (json['validations'] as List)
          .map((e) => Validation.fromJson(e))
          .toList(),
    );
  }
}

class Validation {
  final int id;
  final int fieldId;
  final String validationType;
  final String inputType;
  final String? validationValue;
  final String createdAt;
  final String updatedAt;

  Validation({
    required this.id,
    required this.fieldId,
    required this.validationType,
    required this.inputType,
    this.validationValue,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Validation.fromJson(Map<String, dynamic> json) {
    return Validation(
      id: json['id'],
      fieldId: json['field_id'],
      validationType: json['validation_type'],
      inputType: json['input_type'],
      validationValue: json['validation_value'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class BankListResponse {
  final bool success;
  final String message;

  List<BankData>? bankDetail;

  BankListResponse({
    required this.success,
    required this.message,
    this.bankDetail,
  });

  factory BankListResponse.fromJson(Map<String, dynamic> json) {
    return BankListResponse(
      success: json['status'],
      message: json['message'],
      bankDetail:
          (json['data'] as List).map((e) => BankData.fromJson(e)).toList(),
    );
  }
}
