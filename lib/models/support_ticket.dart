class SupportTicketResponse {
  bool? success;
  List<SupportTicketResponseData>? data;
  Pagination? pagination;
  List<Tickets>? tickets;

  SupportTicketResponse(
      {this.success, this.data, this.pagination, this.tickets});

  SupportTicketResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(SupportTicketResponseData.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
    if (json['tickets'] != null) {
      tickets = [];
      json['tickets'].forEach((v) {
        tickets?.add(Tickets.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data?.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination?.toJson();
    }
    if (this.tickets != null) {
      data['tickets'] = this.tickets?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TicketResponse {
  int? id;
  String? message;
  TicketResponseUser? user;
  String? createdAt;
  List<Attachments>? attachments;

  TicketResponse(
      {this.id, this.message, this.user, this.createdAt, this.attachments});

  TicketResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    message = json['message'];
    user =
        json['user'] != null ? TicketResponseUser.fromJson(json['user']) : null;
    createdAt = json['created_at'];
    if (json['attachments'] != null) {
      attachments = [];
      json['attachments'].forEach((v) {
        attachments?.add(Attachments.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['message'] = this.message;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    data['created_at'] = this.createdAt;
    if (this.attachments != null) {
      data['attachments'] = this.attachments?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TicketResponseUser {
  int? id;
  String? name;
  String? type;

  TicketResponseUser({this.id, this.name, this.type});

  TicketResponseUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['type'] = this.type;
    return data;
  }
}

class SupportTicketResponseData {
  int? id;
  String? ticketNumber;
  int? userId;
  int? transactionId;
  String? ticketType;
  String? priority;
  String? status;
  String? subject;
  String? description;
  AssignedTo? assignedTo;
  String? resolvedAt;
  String? createdAt;
  String? updatedAt;
  Transaction? transaction;
  List<Attachments>? attachments;

  List<TicketResponse>? responses;

  SupportTicketResponseData(
      {this.id,
      this.ticketNumber,
      this.userId,
      this.transactionId,
      this.ticketType,
      this.priority,
      this.status,
      this.subject,
      this.description,
      this.assignedTo,
      this.resolvedAt,
      this.createdAt,
      this.updatedAt,
      this.attachments,
      this.transaction});

  SupportTicketResponseData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketNumber = json['ticket_number'];
    userId = json['user_id'];
    transactionId = json['transaction_id'];
    ticketType = json['ticket_type'];
    priority = json['priority'];
    status = json['status'];
    subject = json['subject'];
    description = json['description'];
    if (json['attachments'] != null) {
      attachments = [];
      json['attachments'].forEach((v) {
        attachments?.add(Attachments.fromJson(v));
      });
    }
    assignedTo = json['assigned_to'] != null
        ? new AssignedTo.fromJson(json['assigned_to'])
        : null;
    resolvedAt = json['resolved_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    transaction = json['transaction'] != null
        ? new Transaction.fromJson(json['transaction'])
        : null;
    if (json['responses'] != null) {
      responses = [];
      json['responses'].forEach((v) {
        responses?.add(TicketResponse.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_number'] = this.ticketNumber;
    data['user_id'] = this.userId;
    data['transaction_id'] = this.transactionId;
    data['ticket_type'] = this.ticketType;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['subject'] = this.subject;
    data['description'] = this.description;
    if (this.attachments != null) {
      data['attachments'] = this.attachments?.map((v) => v.toJson()).toList();
    }
    if (this.assignedTo != null) {
      data['assigned_to'] = this.assignedTo?.toJson();
    }
    data['resolved_at'] = this.resolvedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.transaction != null) {
      data['transaction'] = this.transaction?.toJson();
    }
    if (this.responses != null) {
      data['responses'] = this.responses?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Attachments {
  int? id;
  String? originalName;
  String? fileSizeHuman;
  String? publicUrl;
  String? uploadedAt;

  Attachments(
      {this.id,
      this.originalName,
      this.fileSizeHuman,
      this.publicUrl,
      this.uploadedAt});

  Attachments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    originalName = json['original_name'];
    fileSizeHuman = json['file_size_human'];
    publicUrl = json['public_url'];
    uploadedAt = json['uploaded_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['original_name'] = this.originalName;
    data['file_size_human'] = this.fileSizeHuman;
    data['public_url'] = this.publicUrl;
    data['uploaded_at'] = this.uploadedAt;
    return data;
  }
}

class AssignedTo {
  int? id;
  var customerId;
  String? name;
  var businessName;
  String? email;
  String? preferredLanguage;
  var emailVerifiedAt;
  String? passCode;
  var otp;
  int? status;
  String? userType;
  int? blocked;
  String? createdAt;
  String? updatedAt;
  var country;
  String? countryCode;
  var phone;
  var photo;
  int? kycLevel;
  var userUniqueId;
  int? currencyId;
  var kycManagerId;
  var accountManagerId;
  var gender;
  var dateOfBirth;
  var taxCode;
  var cityId;
  var surname;
  var address;
  var registrationDoc;
  var fullDoc;
  var bankAccountId;
  var contract;
  int? balance;
  var policy;
  var selfPartnerId;
  var commissionPersontage;
  var zip;
  var pointname;
  var residentialState;
  int? discountEligible;

  AssignedTo(
      {this.id,
      this.customerId,
      this.name,
      this.businessName,
      this.email,
      this.preferredLanguage,
      this.emailVerifiedAt,
      this.passCode,
      this.otp,
      this.status,
      this.userType,
      this.blocked,
      this.createdAt,
      this.updatedAt,
      this.country,
      this.countryCode,
      this.phone,
      this.photo,
      this.kycLevel,
      this.userUniqueId,
      this.currencyId,
      this.kycManagerId,
      this.accountManagerId,
      this.gender,
      this.dateOfBirth,
      this.taxCode,
      this.cityId,
      this.surname,
      this.address,
      this.registrationDoc,
      this.fullDoc,
      this.bankAccountId,
      this.contract,
      this.balance,
      this.policy,
      this.selfPartnerId,
      this.commissionPersontage,
      this.zip,
      this.pointname,
      this.residentialState,
      this.discountEligible});

  AssignedTo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customer_id'];
    name = json['name'];
    businessName = json['business_name'];
    email = json['email'];
    preferredLanguage = json['preferred_language'];
    emailVerifiedAt = json['email_verified_at'];
    passCode = json['pass_code'];
    otp = json['otp'];
    status = json['status'];
    userType = json['user_type'];
    blocked = json['blocked'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    country = json['country'];
    countryCode = json['country_code'];
    phone = json['phone'];
    photo = json['photo'];
    kycLevel = json['kyc_level'];
    userUniqueId = json['user_unique_id'];
    currencyId = json['currency_id'];
    kycManagerId = json['kyc_manager_id'];
    accountManagerId = json['account_manager_id'];
    gender = json['gender'];
    dateOfBirth = json['date_of_birth'];
    taxCode = json['tax_code'];
    cityId = json['city_id'];
    surname = json['surname'];
    address = json['address'];
    registrationDoc = json['registration_doc'];
    fullDoc = json['full_doc'];
    bankAccountId = json['bank_account_id'];
    contract = json['contract'];
    balance = json['balance'];
    policy = json['policy'];
    selfPartnerId = json['self_partner_id'];
    commissionPersontage = json['commission_persontage'];
    zip = json['zip'];
    pointname = json['pointname'];
    residentialState = json['residential_state'];
    discountEligible = json['discount_eligible'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['customer_id'] = this.customerId;
    data['name'] = this.name;
    data['business_name'] = this.businessName;
    data['email'] = this.email;
    data['preferred_language'] = this.preferredLanguage;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['pass_code'] = this.passCode;
    data['otp'] = this.otp;
    data['status'] = this.status;
    data['user_type'] = this.userType;
    data['blocked'] = this.blocked;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['country'] = this.country;
    data['country_code'] = this.countryCode;
    data['phone'] = this.phone;
    data['photo'] = this.photo;
    data['kyc_level'] = this.kycLevel;
    data['user_unique_id'] = this.userUniqueId;
    data['currency_id'] = this.currencyId;
    data['kyc_manager_id'] = this.kycManagerId;
    data['account_manager_id'] = this.accountManagerId;
    data['gender'] = this.gender;
    data['date_of_birth'] = this.dateOfBirth;
    data['tax_code'] = this.taxCode;
    data['city_id'] = this.cityId;
    data['surname'] = this.surname;
    data['address'] = this.address;
    data['registration_doc'] = this.registrationDoc;
    data['full_doc'] = this.fullDoc;
    data['bank_account_id'] = this.bankAccountId;
    data['contract'] = this.contract;
    data['balance'] = this.balance;
    data['policy'] = this.policy;
    data['self_partner_id'] = this.selfPartnerId;
    data['commission_persontage'] = this.commissionPersontage;
    data['zip'] = this.zip;
    data['pointname'] = this.pointname;
    data['residential_state'] = this.residentialState;
    data['discount_eligible'] = this.discountEligible;
    return data;
  }
}

class Transaction {
  int? id;
  String? transectionId;
  String? randTransactionId;
  String? transectionType;
  String? feeType;
  String? paymentTransferType;
  var paymentMethodType;
  var serviceSubType;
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
  var receivedAmount;
  var transactionFee;
  var originCountryId;
  var destinationCountryId;
  var originCurrencyCode;
  var destinationCurrencyCode;
  var customerId;
  var userId;
  var beneficiaryId;
  var identificationId;
  var receiptBankDetailId;
  var receiptMobileAccountDetailId;
  var agentCancelRequest;
  var agentCancelDate;
  var accManagerCancelDate;
  var agentRefundDate;
  var cancelReceiptFile;
  var cancelReceiptUploadedAt;
  var createdAt;
  var updatedAt;
  var yellowCardSqncId;
  var tpTrxId;
  var azaBankAccount;
  var azaBankCode;
  var azaPhoneNumber;
  var azaTransferReason;
  var azaMobileProvider;
  var azaIban;
  var azaCountry;
  var azaCashProvider;
  var azaPostalCode;
  var azaPixKeyType;
  var azaPixKeyValue;
  var azaIdentityCardId;
  var azaBranchCode;
  var azaBankAccountType;
  var azaBankName;
  var azaSortCode;
  var azaAccountType;
  var azaTransactionId;
  var externalTransactionId;
  var response;
  var walletId;
  var serviceId;
  var azaIdentificationNumber;
  var azaIdentityCardType;
  var bankNameText;
  var bankCountryText;
  var bankCodeText;
  var bankBranchText;
  var fullRes;
  var azaSenderId;
  var azaRecipientId;
  var azaPayinMethodId;
  var azaPayoutMethodId;
  var azaDocumentId;
  var recipientReference;
  var uuid;
  var openaires;
  var invoiceFileBase64;
  var payoutReference;
  var multipleRateId;
  var paymentType;
  var queueSuccess;
  var event;
  var proofFund;
  var commericalInvoice;
  var queueCount;
  var paymentGatewayId;
  var pickupLocation;
  var partnerId;
  var mobileUserWalletDeposit;
  var partnerCommision;
  var uniqueTransactionId;

  Transaction(
      {this.id,
      this.transectionId,
      this.randTransactionId,
      this.transectionType,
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
      this.azaBankAccount,
      this.azaBankCode,
      this.azaPhoneNumber,
      this.azaTransferReason,
      this.azaMobileProvider,
      this.azaIban,
      this.azaCountry,
      this.azaCashProvider,
      this.azaPostalCode,
      this.azaPixKeyType,
      this.azaPixKeyValue,
      this.azaIdentityCardId,
      this.azaBranchCode,
      this.azaBankAccountType,
      this.azaBankName,
      this.azaSortCode,
      this.azaAccountType,
      this.azaTransactionId,
      this.externalTransactionId,
      this.response,
      this.walletId,
      this.serviceId,
      this.azaIdentificationNumber,
      this.azaIdentityCardType,
      this.bankNameText,
      this.bankCountryText,
      this.bankCodeText,
      this.bankBranchText,
      this.fullRes,
      this.azaSenderId,
      this.azaRecipientId,
      this.azaPayinMethodId,
      this.azaPayoutMethodId,
      this.azaDocumentId,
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
      this.pickupLocation,
      this.partnerId,
      this.mobileUserWalletDeposit,
      this.partnerCommision,
      this.uniqueTransactionId});

  Transaction.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    transectionId = json['transection_id'];
    randTransactionId = json['rand_transaction_id'];
    transectionType = json['transection_type'];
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
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    yellowCardSqncId = json['yellow_card_sqnc_id'];
    tpTrxId = json['tp_trx_id'];
    azaBankAccount = json['aza_bank_account'];
    azaBankCode = json['aza_bank_code'];
    azaPhoneNumber = json['aza_phone_number'];
    azaTransferReason = json['aza_transfer_reason'];
    azaMobileProvider = json['aza_mobile_provider'];
    azaIban = json['aza_iban'];
    azaCountry = json['aza_country'];
    azaCashProvider = json['aza_cash_provider'];
    azaPostalCode = json['aza_postal_code'];
    azaPixKeyType = json['aza_pix_key_type'];
    azaPixKeyValue = json['aza_pix_key_value'];
    azaIdentityCardId = json['aza_identity_card_id'];
    azaBranchCode = json['aza_branch_code'];
    azaBankAccountType = json['aza_bank_account_type'];
    azaBankName = json['aza_bank_name'];
    azaSortCode = json['aza_sort_code'];
    azaAccountType = json['aza_account_type'];
    azaTransactionId = json['aza_transaction_id'];
    externalTransactionId = json['external_transaction_id'];
    response = json['response'];
    walletId = json['wallet_id'];
    serviceId = json['service_id'];
    azaIdentificationNumber = json['aza_identification_number'];
    azaIdentityCardType = json['aza_identity_card_type'];
    bankNameText = json['bank_name_text'];
    bankCountryText = json['bank_country_text'];
    bankCodeText = json['bank_code_text'];
    bankBranchText = json['bank_branch_text'];
    fullRes = json['full_res'];
    azaSenderId = json['aza_sender_id'];
    azaRecipientId = json['aza_recipient_id'];
    azaPayinMethodId = json['aza_payin_method_id'];
    azaPayoutMethodId = json['aza_payout_method_id'];
    azaDocumentId = json['aza_document_id'];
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
    pickupLocation = json['pickup_location'];
    partnerId = json['partner_id'];
    mobileUserWalletDeposit = json['mobile_user_wallet_deposit'];
    partnerCommision = json['partner_commision'];
    uniqueTransactionId = json['unique_transaction_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['transection_id'] = this.transectionId;
    data['rand_transaction_id'] = this.randTransactionId;
    data['transection_type'] = this.transectionType;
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
    data['aza_bank_account'] = this.azaBankAccount;
    data['aza_bank_code'] = this.azaBankCode;
    data['aza_phone_number'] = this.azaPhoneNumber;
    data['aza_transfer_reason'] = this.azaTransferReason;
    data['aza_mobile_provider'] = this.azaMobileProvider;
    data['aza_iban'] = this.azaIban;
    data['aza_country'] = this.azaCountry;
    data['aza_cash_provider'] = this.azaCashProvider;
    data['aza_postal_code'] = this.azaPostalCode;
    data['aza_pix_key_type'] = this.azaPixKeyType;
    data['aza_pix_key_value'] = this.azaPixKeyValue;
    data['aza_identity_card_id'] = this.azaIdentityCardId;
    data['aza_branch_code'] = this.azaBranchCode;
    data['aza_bank_account_type'] = this.azaBankAccountType;
    data['aza_bank_name'] = this.azaBankName;
    data['aza_sort_code'] = this.azaSortCode;
    data['aza_account_type'] = this.azaAccountType;
    data['aza_transaction_id'] = this.azaTransactionId;
    data['external_transaction_id'] = this.externalTransactionId;
    data['response'] = this.response;
    data['wallet_id'] = this.walletId;
    data['service_id'] = this.serviceId;
    data['aza_identification_number'] = this.azaIdentificationNumber;
    data['aza_identity_card_type'] = this.azaIdentityCardType;
    data['bank_name_text'] = this.bankNameText;
    data['bank_country_text'] = this.bankCountryText;
    data['bank_code_text'] = this.bankCodeText;
    data['bank_branch_text'] = this.bankBranchText;
    data['full_res'] = this.fullRes;
    data['aza_sender_id'] = this.azaSenderId;
    data['aza_recipient_id'] = this.azaRecipientId;
    data['aza_payin_method_id'] = this.azaPayinMethodId;
    data['aza_payout_method_id'] = this.azaPayoutMethodId;
    data['aza_document_id'] = this.azaDocumentId;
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
    data['pickup_location'] = this.pickupLocation;
    data['partner_id'] = this.partnerId;
    data['mobile_user_wallet_deposit'] = this.mobileUserWalletDeposit;
    data['partner_commision'] = this.partnerCommision;
    data['unique_transaction_id'] = this.uniqueTransactionId;
    return data;
  }
}

class Pagination {
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  int? from;
  int? to;

  Pagination(
      {this.currentPage,
      this.lastPage,
      this.perPage,
      this.total,
      this.from,
      this.to});

  Pagination.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
    from = json['from'];
    to = json['to'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['current_page'] = this.currentPage;
    data['last_page'] = this.lastPage;
    data['per_page'] = this.perPage;
    data['total'] = this.total;
    data['from'] = this.from;
    data['to'] = this.to;
    return data;
  }
}

class Tickets {
  int? id;
  String? ticketNumber;
  String? subject;
  String? description;
  String? ticketType;
  String? priority;
  String? status;
  AssignedTo? assignedTo;
  Transaction? transaction;
  String? createdAt;
  String? updatedAt;

  Tickets(
      {this.id,
      this.ticketNumber,
      this.subject,
      this.description,
      this.ticketType,
      this.priority,
      this.status,
      this.assignedTo,
      this.transaction,
      this.createdAt,
      this.updatedAt});

  Tickets.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketNumber = json['ticket_number'];
    subject = json['subject'];
    description = json['description'];
    ticketType = json['ticket_type'];
    priority = json['priority'];
    status = json['status'];
    assignedTo = json['assigned_to'] != null
        ? new AssignedTo.fromJson(json['assigned_to'])
        : null;
    transaction = json['transaction'] != null
        ? new Transaction.fromJson(json['transaction'])
        : null;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_number'] = this.ticketNumber;
    data['subject'] = this.subject;
    data['description'] = this.description;
    data['ticket_type'] = this.ticketType;
    data['priority'] = this.priority;
    data['status'] = this.status;
    if (this.assignedTo != null) {
      data['assigned_to'] = this.assignedTo?.toJson();
    }
    if (this.transaction != null) {
      data['transaction'] = this.transaction?.toJson();
    }
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
