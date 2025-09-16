import 'package:siopay/models/user.dart';

class TransactionModel {
  final int id;
  final String transactionId;
  final String transactionType;
  final String status;
  final String paymentMethodType;
  final double amountInUsd;
  final double amountInLocal;
  final int originCountryId;
  final int destinationCountryId;
  final String originCurrencyCode;
  final String destinationCurrencyCode;
  final String receiptBankDetailId;
  final int? receiptMobileAccountDetailId;
  final int userId;
  final String paymentTransferType;
  final int identificationId;
  final String reason;
  final String serviceId;
  final String walletId;
  final String createdAt;
  final String updatedAt;
  UserWallet? userWallet;

  TransactionModel(
      {required this.id,
      required this.transactionId,
      required this.transactionType,
      required this.status,
      required this.paymentMethodType,
      required this.amountInUsd,
      required this.amountInLocal,
      required this.originCountryId,
      required this.destinationCountryId,
      required this.originCurrencyCode,
      required this.destinationCurrencyCode,
      required this.receiptBankDetailId,
      this.receiptMobileAccountDetailId,
      required this.userId,
      required this.paymentTransferType,
      required this.identificationId,
      required this.reason,
      required this.serviceId,
      required this.walletId,
      required this.createdAt,
      required this.updatedAt,
      this.userWallet});

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
        id: json['id'],
        transactionId: json['transection_id'],
        transactionType: json['transection_type'],
        status: json['status'],
        paymentMethodType: json['payment_method_type'],
        amountInUsd: (json['amount_in_usd'] as num).toDouble(),
        amountInLocal: (json['amount_in_local'] as num).toDouble(),
        originCountryId: json['origin_country_id'],
        destinationCountryId: json['destination_country_id'],
        originCurrencyCode: json['origin_currency_code'],
        destinationCurrencyCode: json['destination_currency_code'],
        receiptBankDetailId: json['receipt_bank_detail_id'],
        receiptMobileAccountDetailId: json['receipt_mobile_account_detail_id'],
        userId: json['user_id'],
        paymentTransferType: json['payment_transfer_type'],
        identificationId: json['identification_id'],
        reason: json['reason'],
        serviceId: json['service_id'],
        walletId: json['wallet_id'],
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
        userWallet: json['wallet'] != null
            ? UserWallet.fromJson(json['wallet'])
            : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transection_id': transactionId,
      'transection_type': transactionType,
      'status': status,
      'payment_method_type': paymentMethodType,
      'amount_in_usd': amountInUsd,
      'amount_in_local': amountInLocal,
      'origin_country_id': originCountryId,
      'destination_country_id': destinationCountryId,
      'origin_currency_code': originCurrencyCode,
      'destination_currency_code': destinationCurrencyCode,
      'receipt_bank_detail_id': receiptBankDetailId,
      'receipt_mobile_account_detail_id': receiptMobileAccountDetailId,
      'user_id': userId,
      'payment_transfer_type': paymentTransferType,
      'identification_id': identificationId,
      'reason': reason,
      'service_id': serviceId,
      'wallet_id': walletId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'wallet': (userWallet != null) ? userWallet!.toJson() : null
    };
  }
}
