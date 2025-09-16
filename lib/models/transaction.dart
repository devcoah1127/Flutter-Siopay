import 'dart:ui';

import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/enums/transaction_status.dart';
import 'package:siopay/models/enums/transfer_type.dart';
import 'package:siopay/models/service_product_model.dart';

class TransactionResponse {
  String? type;
  int? id;
  String? createdAt;
  String? amount;
  String? status;
  TransactionData? data;

  TransactionResponse(
      {this.type,
      this.id,
      this.createdAt,
      this.amount,
      this.status,
      this.data});

  TransactionResponse.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    id = json['id'];
    createdAt = json['created_at'];
    amount = json['amount'];
    status = json['status'];
    data = json['data'] != null
        ? new TransactionData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type'] = this.type;
    data['id'] = this.id;
    data['created_at'] = this.createdAt;
    data['amount'] = this.amount;
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data?.toJson();
    }
    return data;
  }
}

class Transaction {
  String transactionId;
  String? reference;
  TransferType? type;
  TransactionStatus? status;
  double? amount;
  double? receivedAmount;
  double? fee;
  String? sendingCountry;
  String? receivingCountry;
  String? beneficiaryId;
  String? beneficiaryAccountName;
  String? beneficiaryAccountNumber;
  String? beneficiaryBank;
  String? createdAt;
  String? cancelReason;

  Transaction(
      {required this.transactionId,
      this.reference,
      this.type,
      this.status,
      this.amount,
      this.receivedAmount,
      this.fee,
      this.sendingCountry,
      this.receivingCountry,
      this.beneficiaryId,
      this.beneficiaryAccountNumber,
      this.beneficiaryAccountName,
      this.beneficiaryBank,
      this.cancelReason,
      this.createdAt});

  factory Transaction.fromJsn(Map jsn) =>
      Transaction(transactionId: jsn['transection_id'] ?? ""
          // reference: jsn['transaction_reference'],
          // type: TransferType.fromString(jsn['transection_type']),
          // status: TransactionStatus.fromString(jsn['status']),
          // amount: double.parse(jsn['amount_in_local'].toString()),
          // receivedAmount: double.parse(jsn['received_amount'].toString()),
          // fee: double.parse(jsn['transaction_fee'].toString()),
          // sendingCountry: jsn['sending_country_code'],
          // receivingCountry: jsn['receiving_country_code'],
          // beneficiaryId: jsn['beneficiary_id'].toString(),
          // beneficiaryAccountNumber: jsn['beneficiary_account_number'],
          // beneficiaryAccountName: jsn['beneficiary_account_name'],
          // beneficiaryBank: jsn['beneficiary_bank_name'],
          // cancelReason: jsn['cancel_reason'],
          // createdAt: jsn['created_at'
          // ]
          );
}

class TransferAmount {
  double amount;
  String currency;
  String? details;

  TransferAmount({required this.amount, required this.currency, this.details});

  factory TransferAmount.fromJsn(Map jsn) => TransferAmount(
      amount: jsn['amount'],
      currency: jsn['currency'],
      details: jsn['details']);
}

class TransferDestination {
  String name;
  String account;

  TransferDestination({required this.name, required this.account});

  factory TransferDestination.fromJsn(Map jsn) =>
      TransferDestination(name: jsn['name'], account: jsn['account']);
}

class TransactionData {
  int? id;
  String? transectionId;
  var transactionId;

  String? randTransactionId;
  String? transectionType;
  String? transactionType;
  String? feeType;
  String? paymentTransferType;
  String? paymentMethodType;
  String? serviceSubType;
  var siopayTrxId;
  var siopayTrxDate;
  String? networkId;
  String? channelId;
  String? reason;
  String? status;
  var trRejectReason;
  String? exchangeRate;
  var amountInUsd;
  var amountInLocal;
  int? receivedAmount;
  var transactionFee;
  int? originCountryId;
  int? destinationCountryId;
  String? originCurrencyCode;
  String? destinationCurrencyCode;
  int? customerId;
  int? userId;
  int? beneficiaryId;
  int? identificationId;
  int? receiptBankDetailId;
  int? receiptMobileAccountDetailId;
  var agentCancelRequest;
  var agentCancelDate;
  var accManagerCancelDate;
  var agentRefundDate;
  var cancelReceiptFile;
  var cancelReceiptUploadedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  var yellowCardSqncId;
  var tpTrxId;
  // String? azaBankAccount;
  // String? azaBankCode;
  // String? azaPhoneNumber;
  // String? azaTransferReason;
  // String? azaMobileProvider;
  // String? azaIban;
  // var azaCountry;
  // var azaCashProvider;
  // var azaPostalCode;
  // var azaPixKeyType;
  // var azaPixKeyValue;
  // var azaIdentityCardId;
  // var azaBranchCode;
  // String? azaBankAccountType;
  // String? azaBankName;
  // String? azaSortCode;
  // String? azaAccountType;
  // String? azaTransactionId;
  String? externalTransactionId;
  String? response;
  int? walletId;
  int? serviceId;
  // String? azaIdentificationNumber;
  // String? azaIdentityCardType;
  String? bankNameText;
  String? bankCountryText;
  String? bankCodeText;
  String? bankBranchText;
  String? fullRes;
  // var azaSenderId;
  // var azaRecipientId;
  // var azaPayinMethodId;
  // var azaPayoutMethodId;
  // var azaDocumentId;
  var recipientReference;
  var uuid;
  var openaires;
  var invoiceFileBase64;
  String? payoutReference;
  int? multipleRateId;
  String? paymentType;
  var queueSuccess;
  String? event;
  String? proofFund;
  String? commericalInvoice;
  int? queueCount;
  int? paymentGatewayId;
  Beneficiary? beneficiary;
  var countryId;
  var previousBalance;
  var newBalance;
  Service? service;
  var uniqueTransactionId;

  TransactionData(
      {this.id,
      this.transectionId,
      this.randTransactionId,
      this.transactionId,
      this.transectionType,
      this.transactionType,
      this.feeType,
      this.paymentTransferType,
      this.paymentMethodType,
      this.serviceSubType,
      this.siopayTrxId,
      this.siopayTrxDate,
      this.networkId,
      this.channelId,
      this.reason,
      this.status,
      this.trRejectReason,
      this.exchangeRate,
      this.amountInUsd,
      this.amountInLocal,
      this.receivedAmount,
      this.transactionFee,
      this.originCountryId,
      this.destinationCountryId,
      this.originCurrencyCode,
      this.destinationCurrencyCode,
      this.customerId,
      this.userId,
      this.beneficiaryId,
      this.identificationId,
      this.receiptBankDetailId,
      this.receiptMobileAccountDetailId,
      this.agentCancelRequest,
      this.agentCancelDate,
      this.accManagerCancelDate,
      this.agentRefundDate,
      this.cancelReceiptFile,
      this.cancelReceiptUploadedAt,
      this.createdAt,
      this.updatedAt,
      this.yellowCardSqncId,
      this.tpTrxId,
      // this.azaBankAccount,
      // this.azaBankCode,
      // this.azaPhoneNumber,
      // this.azaTransferReason,
      // this.azaMobileProvider,
      // this.azaIban,
      // this.azaCountry,
      // this.azaCashProvider,
      // this.azaPostalCode,
      // this.azaPixKeyType,
      // this.azaPixKeyValue,
      // this.azaIdentityCardId,
      // this.azaBranchCode,
      // this.azaBankAccountType,
      // this.azaBankName,
      // this.azaSortCode,
      // this.azaAccountType,
      // this.azaTransactionId,
      this.externalTransactionId,
      this.response,
      this.walletId,
      this.serviceId,
      // this.azaIdentificationNumber,
      // this.azaIdentityCardType,
      this.bankNameText,
      this.bankCountryText,
      this.bankCodeText,
      this.bankBranchText,
      this.fullRes,
      // this.azaSenderId,
      // this.azaRecipientId,
      // this.azaPayinMethodId,
      // this.azaPayoutMethodId,
      // this.azaDocumentId,
      this.recipientReference,
      this.uuid,
      this.openaires,
      this.invoiceFileBase64,
      this.payoutReference,
      this.multipleRateId,
      this.paymentType,
      this.queueSuccess,
      this.event,
      this.proofFund,
      this.commericalInvoice,
      this.queueCount,
      this.paymentGatewayId,
      this.beneficiary,
      this.countryId,
      this.previousBalance,
      this.service,
      this.newBalance,
      this.uniqueTransactionId});

  TransactionData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    transectionId = json['transection_id'];
    randTransactionId = json['rand_transaction_id'];
    transectionType = json['transection_type'];
    transactionId = json['transaction_id'];
    transactionType = json['transaction_type'];
    feeType = json['fee_type'];
    paymentTransferType = json['payment_transfer_type'];
    paymentMethodType = json['payment_method_type'];
    serviceSubType = json['service_sub_type'];
    siopayTrxId = json['siopay_trx_id'];
    siopayTrxDate = json['siopay_trx_date'];
    networkId = json['network_id'];
    channelId = json['channel_id'];
    reason = json['reason'];
    status = json['status'];
    trRejectReason = json['tr_reject_reason'];
    exchangeRate = json['exchange_rate'];
    amountInUsd = json['amount_in_usd'];
    amountInLocal = json['amount_in_local'];
    receivedAmount = json['received_amount'];
    transactionFee = json['transaction_fee'];
    originCountryId = json['origin_country_id'];
    destinationCountryId = json['destination_country_id'];
    originCurrencyCode = json['origin_currency_code'];
    destinationCurrencyCode = json['destination_currency_code'];
    customerId = json['customer_id'];
    userId = json['user_id'];
    beneficiaryId = json['beneficiary_id'];
    identificationId = json['identification_id'];
    receiptBankDetailId = json['receipt_bank_detail_id'];
    receiptMobileAccountDetailId = json['receipt_mobile_account_detail_id'];
    agentCancelRequest = json['agent_cancel_request'];
    agentCancelDate = json['agent_cancel_date'];
    accManagerCancelDate = json['acc_manager_cancel_date'];
    agentRefundDate = json['agent_refund_date'];
    cancelReceiptFile = json['cancel_receipt_file'];
    cancelReceiptUploadedAt = json['cancel_receipt_uploaded_at'];
    createdAt = DateTime.parse(json['created_at']);
    updatedAt = DateTime.parse(json['updated_at']);
    yellowCardSqncId = json['yellow_card_sqnc_id'];
    tpTrxId = json['tp_trx_id'];
    // azaBankAccount = json['aza_bank_account'];
    // azaBankCode = json['aza_bank_code'];
    // azaPhoneNumber = json['aza_phone_number'];
    // azaTransferReason = json['aza_transfer_reason'];
    // azaMobileProvider = json['aza_mobile_provider'];
    // azaIban = json['aza_iban'];
    // azaCountry = json['aza_country'];
    // azaCashProvider = json['aza_cash_provider'];
    // azaPostalCode = json['aza_postal_code'];
    // azaPixKeyType = json['aza_pix_key_type'];
    // azaPixKeyValue = json['aza_pix_key_value'];
    // azaIdentityCardId = json['aza_identity_card_id'];
    // azaBranchCode = json['aza_branch_code'];
    // azaBankAccountType = json['aza_bank_account_type'];
    // azaBankName = json['aza_bank_name'];
    // azaSortCode = json['aza_sort_code'];
    // azaAccountType = json['aza_account_type'];
    // azaTransactionId = json['aza_transaction_id'];
    externalTransactionId = json['external_transaction_id'];
    response = json['response'];
    walletId = json['wallet_id'];
    serviceId = json['service_id'];
    // azaIdentificationNumber = json['aza_identification_number'];
    // azaIdentityCardType = json['aza_identity_card_type'];
    bankNameText = json['bank_name_text'];
    bankCountryText = json['bank_country_text'];
    bankCodeText = json['bank_code_text'];
    bankBranchText = json['bank_branch_text'];
    fullRes = json['full_res'];
    // azaSenderId = json['aza_sender_id'];
    // azaRecipientId = json['aza_recipient_id'];
    // azaPayinMethodId = json['aza_payin_method_id'];
    // azaPayoutMethodId = json['aza_payout_method_id'];
    // azaDocumentId = json['aza_document_id'];
    recipientReference = json['recipient_reference'];
    uuid = json['uuid'];
    openaires = json['openaires'];
    invoiceFileBase64 = json['invoice_file_base64'];
    payoutReference = json['payout_reference'];
    multipleRateId = json['multiple_rate_id'];
    paymentType = json['payment_type'];
    queueSuccess = json['queue_success'];
    event = json['event'];
    proofFund = json['proof_fund'];
    commericalInvoice = json['commerical_invoice'];
    queueCount = json['queue_count'];
    paymentGatewayId = json['payment_gateway_id'];
    beneficiary = json['beneficiary'] != null
        ? Beneficiary.fromJson(json['beneficiary'])
        : null;
    countryId = json['country_id'];
    previousBalance = json['previous_balance'];
    newBalance = json['new_balance'];
    service =
        json['service'] != null ? new Service.fromJson(json['service']) : null;
    uniqueTransactionId = json['unique_transaction_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['transection_id'] = this.transectionId;
    data['transaction_id'] = this.transactionId;
    data['rand_transaction_id'] = this.randTransactionId;
    data['transection_type'] = this.transectionType;
    data['transaction_type'] = this.transactionType;
    data['fee_type'] = this.feeType;
    data['payment_transfer_type'] = this.paymentTransferType;
    data['payment_method_type'] = this.paymentMethodType;
    data['service_sub_type'] = this.serviceSubType;
    data['siopay_trx_id'] = this.siopayTrxId;
    data['siopay_trx_date'] = this.siopayTrxDate;
    data['network_id'] = this.networkId;
    data['channel_id'] = this.channelId;
    data['reason'] = this.reason;
    data['status'] = this.status;
    data['tr_reject_reason'] = this.trRejectReason;
    data['exchange_rate'] = this.exchangeRate;
    data['amount_in_usd'] = this.amountInUsd;
    data['amount_in_local'] = this.amountInLocal;
    data['received_amount'] = this.receivedAmount;
    data['transaction_fee'] = this.transactionFee;
    data['origin_country_id'] = this.originCountryId;
    data['destination_country_id'] = this.destinationCountryId;
    data['origin_currency_code'] = this.originCurrencyCode;
    data['destination_currency_code'] = this.destinationCurrencyCode;
    data['customer_id'] = this.customerId;
    data['user_id'] = this.userId;
    data['beneficiary_id'] = this.beneficiaryId;
    data['identification_id'] = this.identificationId;
    data['receipt_bank_detail_id'] = this.receiptBankDetailId;
    data['receipt_mobile_account_detail_id'] =
        this.receiptMobileAccountDetailId;
    data['agent_cancel_request'] = this.agentCancelRequest;
    data['agent_cancel_date'] = this.agentCancelDate;
    data['acc_manager_cancel_date'] = this.accManagerCancelDate;
    data['agent_refund_date'] = this.agentRefundDate;
    data['cancel_receipt_file'] = this.cancelReceiptFile;
    data['cancel_receipt_uploaded_at'] = this.cancelReceiptUploadedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['yellow_card_sqnc_id'] = this.yellowCardSqncId;
    data['tp_trx_id'] = this.tpTrxId;
    // data['aza_bank_account'] = this.azaBankAccount;
    // data['aza_bank_code'] = this.azaBankCode;
    // data['aza_phone_number'] = this.azaPhoneNumber;
    // data['aza_transfer_reason'] = this.azaTransferReason;
    // data['aza_mobile_provider'] = this.azaMobileProvider;
    // data['aza_iban'] = this.azaIban;
    // data['aza_country'] = this.azaCountry;
    // data['aza_cash_provider'] = this.azaCashProvider;
    // data['aza_postal_code'] = this.azaPostalCode;
    // data['aza_pix_key_type'] = this.azaPixKeyType;
    // data['aza_pix_key_value'] = this.azaPixKeyValue;
    // data['aza_identity_card_id'] = this.azaIdentityCardId;
    // data['aza_branch_code'] = this.azaBranchCode;
    // data['aza_bank_account_type'] = this.azaBankAccountType;
    // data['aza_bank_name'] = this.azaBankName;
    // data['aza_sort_code'] = this.azaSortCode;
    // data['aza_account_type'] = this.azaAccountType;
    // data['aza_transaction_id'] = this.azaTransactionId;
    data['external_transaction_id'] = this.externalTransactionId;
    data['response'] = this.response;
    data['wallet_id'] = this.walletId;
    data['service_id'] = this.serviceId;
    // data['aza_identification_number'] = this.azaIdentificationNumber;
    // data['aza_identity_card_type'] = this.azaIdentityCardType;
    data['bank_name_text'] = this.bankNameText;
    data['bank_country_text'] = this.bankCountryText;
    data['bank_code_text'] = this.bankCodeText;
    data['bank_branch_text'] = this.bankBranchText;
    data['full_res'] = this.fullRes;
    // data['aza_sender_id'] = this.azaSenderId;
    // data['aza_recipient_id'] = this.azaRecipientId;
    // data['aza_payin_method_id'] = this.azaPayinMethodId;
    // data['aza_payout_method_id'] = this.azaPayoutMethodId;
    // data['aza_document_id'] = this.azaDocumentId;
    data['recipient_reference'] = this.recipientReference;
    data['uuid'] = this.uuid;
    data['openaires'] = this.openaires;
    data['invoice_file_base64'] = this.invoiceFileBase64;
    data['payout_reference'] = this.payoutReference;
    data['multiple_rate_id'] = this.multipleRateId;
    data['payment_type'] = this.paymentType;
    data['queue_success'] = this.queueSuccess;
    data['event'] = this.event;
    data['proof_fund'] = this.proofFund;
    data['commerical_invoice'] = this.commericalInvoice;
    data['queue_count'] = this.queueCount;
    data['payment_gateway_id'] = this.paymentGatewayId;
    data['beneficiary'] = this.beneficiary?.toJson();
    data['country_id'] = this.countryId;
    data['previous_balance'] = this.previousBalance;

    data['new_balance'] = this.newBalance;
    if (this.service != null) {
      data['service'] = this.service?.toJson();
    }
    data['unique_transaction_id'] = this.uniqueTransactionId;
    return data;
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
