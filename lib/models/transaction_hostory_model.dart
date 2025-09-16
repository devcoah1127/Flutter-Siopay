class TransactionHistoryModel {
  final List<MoneyTransferModel> moneyTransfer;
  final List<TopupModel> topup;
  final List<WalletLedgerModel> walletLedger;

  TransactionHistoryModel({
    required this.moneyTransfer,
    required this.topup,
    required this.walletLedger,
  });

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryModel(
      moneyTransfer: (json['money_transfer'] as List<dynamic>)
          .map((e) => MoneyTransferModel.fromJson(e))
          .toList(),
      topup: (json['topup'] as List<dynamic>)
          .map((e) => TopupModel.fromJson(e))
          .toList(),
      walletLedger: (json['wallet_ledger'] as List<dynamic>)
          .map((e) => WalletLedgerModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'money_transfer': moneyTransfer.map((e) => e.toJson()).toList(),
        'topup': topup.map((e) => e.toJson()).toList(),
        'wallet_ledger': walletLedger.map((e) => e.toJson()).toList(),
      };
}

class WalletLedgerModel {
  final int id;
  var walletId;
  var serviceId;
  final String transactionType;
  var amount;
  var previousBalance;
  var newBalance;
  var description;
  var date;
  var createdAt;
  var updatedAt;
  var status;
  var transactionId;

  var uniquetransactionid;

  WalletLedgerModel(
      {required this.id,
      required this.walletId,
      required this.serviceId,
      required this.transactionType,
      required this.amount,
      required this.previousBalance,
      required this.newBalance,
      required this.description,
      required this.date,
      required this.createdAt,
      required this.updatedAt,
      required this.transactionId,
      this.status,
      this.uniquetransactionid});

  factory WalletLedgerModel.fromJson(Map<String, dynamic> json) {
    return WalletLedgerModel(
      id: json['id'],
      walletId: json['wallet_id'],
      serviceId: json['service_id'],
      transactionType: json['transaction_type'],
      amount: json['amount'] ?? "0",
      previousBalance: json['previous_balance'] ?? "0",
      newBalance: json['new_balance'] ?? "0.00",
      description: json['description'],
      status: json['status'] == null ? null : json['status'],
      date: json['date'] == null ? null : DateTime.parse(json['date']),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at']),
      transactionId:
          json['transaction_id'] == null ? null : json['transaction_id'],
      uniquetransactionid: json['uniquetransactionid'] == null
          ? null
          : json['uniquetransactionid'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wallet_id': walletId,
      'service_id': serviceId,
      'transaction_type': transactionType,
      'amount': amount,
      'previous_balance': previousBalance,
      'new_balance': newBalance,
      'description': description,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'transaction_id': transactionId,
      "status": status,
      "uniquetransactionid": uniquetransactionid
    };
  }
}

class TopupModel {
  final int id;
  final String transectionId;
  final String transectionType;
  final String feeType;
  final String paymentTransferType;
  final String paymentMethodType;
  final String serviceSubType;
  final String reason;
  final String status;
  final double amountInUsd;
  final double amountInLocal;
  final int originCountryId;
  final int destinationCountryId;
  final String originCurrencyCode;
  final String destinationCurrencyCode;
  final int userId;
  final int identificationId;
  final int receiptBankDetailId;
  final DateTime createdAt;
  final int walletId;
  final int serviceId;
  Service? service;

  TopupModel(
      {required this.id,
      required this.transectionId,
      required this.transectionType,
      required this.feeType,
      required this.paymentTransferType,
      required this.paymentMethodType,
      required this.serviceSubType,
      required this.reason,
      required this.status,
      required this.amountInUsd,
      required this.amountInLocal,
      required this.originCountryId,
      required this.destinationCountryId,
      required this.originCurrencyCode,
      required this.destinationCurrencyCode,
      required this.userId,
      required this.identificationId,
      required this.receiptBankDetailId,
      required this.createdAt,
      required this.walletId,
      required this.serviceId,
      this.service});

  factory TopupModel.fromJson(Map<String, dynamic> json) {
    var data = TopupModel(
        id: json['id'],
        transectionId: json['transection_id'],
        transectionType: json['transection_type'],
        feeType: json['fee_type'],
        paymentTransferType: json['payment_transfer_type'],
        paymentMethodType: json['payment_method_type'],
        serviceSubType: json['service_sub_type'] ?? "",
        reason: (json['reason'] ?? "").toString(),
        status: json['status'],
        amountInUsd: (json['amount_in_usd'] as num).toDouble(),
        amountInLocal: (json['amount_in_local'] as num).toDouble(),
        originCountryId: 0,
        // originCountryId: json['origin_country_id'],
        destinationCountryId: json['destination_country_id'],
        originCurrencyCode: json['origin_currency_code'],
        destinationCurrencyCode: json['destination_currency_code'],
        userId: json['user_id'],
        identificationId: json['identification_id'],
        receiptBankDetailId: json['receipt_bank_detail_id'],
        createdAt: DateTime.parse(json['created_at']),
        walletId: json['wallet_id'],
        serviceId: json['service_id'],
        service: json['service'] != null
            ? new Service.fromJson(json['service'])
            : null);
    return data;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transection_id': transectionId,
      'transection_type': transectionType,
      'fee_type': feeType,
      'payment_transfer_type': paymentTransferType,
      'payment_method_type': paymentMethodType,
      'service_sub_type': serviceSubType,
      'reason': reason,
      'status': status,
      'amount_in_usd': amountInUsd,
      'amount_in_local': amountInLocal,
      'origin_country_id': originCountryId,
      'destination_country_id': destinationCountryId,
      'origin_currency_code': originCurrencyCode,
      'destination_currency_code': destinationCurrencyCode,
      'user_id': userId,
      'identification_id': identificationId,
      'receipt_bank_detail_id': receiptBankDetailId,
      'created_at': createdAt.toIso8601String(),
      'wallet_id': walletId,
      'service_id': serviceId,
      "service": service
    };
  }
}

class Service {
  int? id;
  String? randCode;
  String? name;
  int? status;
  String? logo;
  var serviceCharges;
  String? url;
  String? createdAt;
  String? updatedAt;
  int? subServiceId;
  int? mobileAvailability;

  Service(
      {this.id,
      this.randCode,
      this.name,
      this.status,
      this.logo,
      this.serviceCharges,
      this.url,
      this.createdAt,
      this.updatedAt,
      this.subServiceId,
      this.mobileAvailability});

  Service.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    randCode = json['rand_code'];
    name = json['name'];
    status = json['status'];
    logo = json['logo'];
    serviceCharges = json['service_charges'];
    url = json['url'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    subServiceId = json['sub_service_id'];
    mobileAvailability = json['mobile_availability'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['rand_code'] = this.randCode;
    data['name'] = this.name;
    data['status'] = this.status;
    data['logo'] = this.logo;
    data['service_charges'] = this.serviceCharges;
    data['url'] = this.url;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['sub_service_id'] = this.subServiceId;
    data['mobile_availability'] = this.mobileAvailability;
    return data;
  }
}

class MoneyTransferModel {
  final int? id;
  final String? transectionId;
  final String? transectionType;
  final String? feeType;
  final String? paymentTransferType;
  var paymentMethodType;
  var serviceSubType;
  final String? reason;
  final String? status;
  final double? amountInUsd;
  final double? amountInLocal;
  final int? originCountryId;
  final int? destinationCountryId;
  final String? originCurrencyCode;
  final String? destinationCurrencyCode;
  final int? userId;
  final int? identificationId;
  final int? receiptBankDetailId;
  final DateTime? createdAt;
  final int? walletId;
  final int? serviceId;
  Service? service;

  MoneyTransferModel(
      {this.id,
      this.transectionId,
      this.transectionType,
      this.feeType,
      this.paymentTransferType,
      this.paymentMethodType,
      this.serviceSubType,
      this.reason,
      this.status,
      this.amountInUsd,
      this.amountInLocal,
      this.originCountryId,
      this.destinationCountryId,
      this.originCurrencyCode,
      this.destinationCurrencyCode,
      this.userId,
      this.identificationId,
      this.receiptBankDetailId,
      this.createdAt,
      this.walletId,
      this.serviceId,
      this.service});

  factory MoneyTransferModel.fromJson(Map<String, dynamic> json) {
    var data = MoneyTransferModel(
        id: json['id'],
        transectionId: json['transection_id'],
        transectionType: json['transection_type'],
        feeType: json['fee_type'],
        paymentTransferType: json['payment_transfer_type'],
        paymentMethodType: json['payment_method_type'],
        serviceSubType: json['service_sub_type'] ?? "",
        reason: (json['reason'] ?? "").toString(),
        status: json['status'],
        amountInUsd: json['amount_in_usd'] == null
            ? 0
            : (json['amount_in_usd']).toDouble(),
        amountInLocal: json['amount_in_local'] == null
            ? 0
            : (json['amount_in_local']).toDouble(),
        originCountryId: 0,
        // originCountryId: json['origin_country_id'],
        destinationCountryId: json['destination_country_id'],
        originCurrencyCode: json['origin_currency_code'],
        destinationCurrencyCode: json['destination_currency_code'],
        userId: json['user_id'],
        identificationId: json['identification_id'],
        receiptBankDetailId: json['receipt_bank_detail_id'],
        createdAt: DateTime.parse(json['created_at']),
        walletId: json['wallet_id'],
        serviceId: json['service_id'],
        service: json['service'] != null
            ? new Service.fromJson(json['service'])
            : null);
    return data;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transection_id': transectionId,
      'transection_type': transectionType,
      'fee_type': feeType,
      'payment_transfer_type': paymentTransferType,
      'payment_method_type': paymentMethodType,
      'service_sub_type': serviceSubType,
      'reason': reason,
      'status': status,
      'amount_in_usd': amountInUsd,
      'amount_in_local': amountInLocal,
      'origin_country_id': originCountryId,
      'destination_country_id': destinationCountryId,
      'origin_currency_code': originCurrencyCode,
      'destination_currency_code': destinationCurrencyCode,
      'user_id': userId,
      'identification_id': identificationId,
      'receipt_bank_detail_id': receiptBankDetailId,
      'created_at': createdAt?.toIso8601String(),
      'wallet_id': walletId,
      'service_id': serviceId,
      'service': service
    };
  }
}
