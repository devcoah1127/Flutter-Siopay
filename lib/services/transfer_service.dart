import 'dart:convert';

import 'package:dart_countries/dart_countries.dart';
import 'package:flutter/cupertino.dart';
import 'package:siopay/models/ad.dart';
import 'package:siopay/models/bank.dart';
import 'package:siopay/models/policy_links.dart';
import 'package:siopay/models/purpose_relation_model.dart';
import 'package:siopay/models/exchange_rate_response.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/service_product_model.dart';
import 'package:siopay/models/single_service_model.dart';
import 'package:siopay/models/support_ticket.dart';
import 'package:siopay/models/transaction.dart';
import 'package:siopay/models/transaction_hostory_model.dart';
import 'package:siopay/models/transaction_top_up_model.dart';
import 'package:siopay/models/transfer_settings.dart';
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/models/country.dart' as c;

import '../models/bank_info_detail.dart';
import '../models/check_phone_response_model.dart';
import '../models/transfer_response_model.dart';

class TransferService {
  NetworkClient client = NetworkClient();

  ValueNotifier trxNotifier = ValueNotifier('_value');

  final relationships = const [
    'Aunt',
    'Brother',
    'Brother-in-law',
    'Cousin',
    'Daughter',
    'Daughter-in-law',
    'Father',
    'Father-in-law',
    'Fiancee',
    'Friend',
    'Grand Daughter',
    'Grand Father',
    'Grand Mother',
    'Grand Parent',
    'Grand Son',
    'Husband',
    'Mother',
    'Mother-in-law',
    'Nephew',
    'Niece',
    'Self',
    'Sister',
    'Sister-in-law',
    'Son',
    'Son-in-law',
    'Spouse',
    'Uncle',
    'Wife',
    'Work Colleague',
  ];

  final transferReasons = const [
    'Buying Property',
    'Construction',
    'Tuition Fee',
    'Donation',
    'Family Support',
    'Loan',
    'Medical Treatment',
    'Property Payment',
    'Savings',
    'Self'
  ];

  List<c.Country>? _allCountries;
  List<c.Country>? _sendingCountries;
  List<c.Country>? _receivingCountries;
  List<ServiceModel>? _services;
  List<String>? transactionStatuses = [];

  Future<NetworkResult> getTransactionHistory(dynamic query) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST, path: "get-transactions", body: query);

      if (response is SuccessState) {
        transactionStatuses = List<String>.from(
            jsonDecode(response.value)['transaction_statuses'] ?? []);
        return NetworkResult.success((jsonDecode(response.value)['data']
                as List)
            .map<TransactionResponse>((e) => TransactionResponse.fromJson(e))
            .toList());
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getServices() async {
    if (_services != null) return NetworkResult.success(_services);

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'services',
      );

      if (response is SuccessState) {
        List<dynamic> data = jsonDecode(response.value)['data'];
        _services = data.map((e) => ServiceModel.fromJson(e)).toList();

        return NetworkResult.success(_services);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getSingleServiceDetail(String id) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'service/$id',
      );

      if (response is SuccessState) {
        var data = jsonDecode(response.value)['data'];
        var service = SingleServiceModel.fromJson(data);

        return NetworkResult.success(service);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getFeeTypes() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/countries/topup',
      );

      if (response is SuccessState) {
        var data = jsonDecode(response.value);
        var service = FeeDataModel.fromJson(data);

        return NetworkResult.success(service);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getCountries() async {
    NetworkClient client = NetworkClient();

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/countries',
      );
// /fee-type
      if (response is SuccessState) {
        var data = jsonDecode(response.value);
        var service = CountryModel.fromJson(data);

        return NetworkResult.success(service);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getCountriesWithAuth() async {
    NetworkClient client = NetworkClient();

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/countries/fee-type',
      );

      if (response is SuccessState) {
        var data = jsonDecode(response.value);
        var service = CountryModel.fromJson(data);

        return NetworkResult.success(service);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getRelationAndPurpose() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/porpous/relation',
      );

      if (response is SuccessState) {
        var data = jsonDecode(response.value)['data'];
        var service = PurposeReasonModel.fromJson(data);

        return NetworkResult.success(service);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getBankType(req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST, path: 'get/bank/list', body: req);

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        var result = BankListResponse.fromJson(data);

        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getAllCountries() async {
    if (_allCountries != null) return NetworkResult.success(_allCountries);

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        isBasicAuth: true,
        requestType: RequestType.GET,
        path: "countries",
      );

      if (response is SuccessState) {
        _allCountries = (jsonDecode(response.value)['data'] as List)
            .map<c.Country>((e) => c.Country.fromJsn(e))
            .toList();

        return NetworkResult.success(_allCountries);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getSendingCountries() async {
    if (_sendingCountries != null)
      return NetworkResult.success(_sendingCountries);

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        isBasicAuth: true,
        requestType: RequestType.GET,
        path: "sending-countries",
      );

      if (response is SuccessState) {
        _sendingCountries = (jsonDecode(response.value)['data'] as List)
            .map<c.Country>((e) => c.Country.fromJsn(e))
            .toList();

        return NetworkResult.success(_sendingCountries);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getRecCountries() async {
    if (_receivingCountries != null)
      return NetworkResult.success(_receivingCountries);

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        isBasicAuth: true,
        requestType: RequestType.GET,
        path: "receiving-countries",
      );

      if (response is SuccessState) {
        _receivingCountries = (jsonDecode(response.value)['data'] as List)
            .map<c.Country>((e) => c.Country.fromJsn(e))
            .toList();

        return NetworkResult.success(_receivingCountries);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getAds() async {
    var lst = <Ad>[
      Ad(
        id: 1,
        image: 'https://picsum.photos/200/300',
        link: 'https://siopay.eu',
      ),
      Ad(
        id: 1,
        image:
            'https://img.freepik.com/free-psd/3d-illustration-human-avatar-profile_23-2150671142.jpg?size=626&ext=jpg&ga=GA1.1.796947773.1701064161&semt=sph',
        link: 'https://siopay.eu',
      ),
      Ad(
        id: 1,
        image: 'https://picsum.photos/400/400',
        link: 'https://siopay.eu',
      ),
      Ad(
        id: 1,
        image:
            'https://img.paisawapas.com/ovz3vew9pw/2022/07/31154711/Feat-17.jpg',
        link: 'https://siopay.eu',
      ),
      Ad(
        id: 1,
        image: 'https://picsum.photos/200',
        link: 'https://siopay.eu',
      ),
    ];

    await Future.delayed(const Duration(seconds: 1));

    return NetworkResult.success(lst);
  }

  Future<NetworkResult> getBanks(String country) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET,
          path: "supported-banks/by-country?country=$country");

      if (response is SuccessState) {
        return NetworkResult.success(
            (jsonDecode(response.value)['data'] as List)
                .map<Bank>((e) => Bank.fromJson(e))
                .toList());
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getTransferSettings(
      String sendingCountry, String receivingCountry) async {
    var res = TransferSettings(
        destinationCountry:
            countries.firstWhere((e) => e.name == receivingCountry),
        payoutChannels: [],
        pickupChannels: [

      ]
    );

    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path:
            "payout-channels/by-country?s_country=$sendingCountry&rx_country=$receivingCountry",
      );

      if (response is SuccessState) {
        res.payoutChannels = (jsonDecode(response.value)['data'] as List)
            .map<PayoutChannel>((e) => PayoutChannel.fromJsn(e))
            .toList();

        return NetworkResult.success(res);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> paymentIntent(dynamic req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST, path: "create-transaction", body: req);

      if (response is SuccessState) {
        return NetworkResult.success((jsonDecode(response.value)['data']));
      } else {
        return response;
      }
    });
  }

///////////////////////////////////////////////////////
///////////////////////////////////////////////////////
/////////////      Services API        ////////////////
  ///
  ///
  ///
// api_services.dart
  Future<NetworkResult> checkPhoneNumber({
    required String countryId,
    required String mobileNo,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'request/reloadly/checkPhoneNo',
        body: {
          'country_id': countryId,
          'mobile_no': mobileNo,
        },
        isFormData: true,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        var result = CheckPhoneModel.fromJson(data);
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getConversionRate({
    required String amountUsd,
    required String destinationCountryId,
    required String operatorId,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'get-conversion-rate',
        body: {
          'amount_usd': amountUsd,
          'destination_country_id': destinationCountryId,
          'operatorId': operatorId,
          'conversion': 'reloadly',
        },
        isFormData: true,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> performTopupTransaction({
    required String walletId,
    required String serviceId,
    required String mobileNo,
    required String? destinationCountryId,
    // Reloadly-specific
    String? countryCode,
    String? operatorId,
    String? amountUsd,
    String? amountInLocal,
    String? destinationCurrencyCode,
    // DtOne-specific
    String? type,
    String? serviceSubType,
    String? productId,
    String? productRate,
    bool isReloadly = true,
  }) async {
    return await Utils.tryNCatch(() async {
      final body = {
        'wallet_id': walletId,
        'service_id': serviceId,
        'mobile_no': mobileNo,
        'destination_country_id': destinationCountryId,
        'transaction_type': isReloadly ? 'reloadly' : 'dtone',
        if (isReloadly) ...{
          '_method': 'POST',
          'countryCode': countryCode,
          'operatorId': operatorId,
          'amount_usd': amountUsd,
          'amount_in_local': amountInLocal,
          'destination_currency_code': destinationCurrencyCode,
        } else ...{
          'type': type,
          'service_sub_type': serviceSubType,
          'product_id': productId,
          'product_rate': productRate,
        }
      };

      final response = await client.request(
        requestType: RequestType.POST,
        path: 'store/topup/transaction',
        isFormData: true,
        body: body,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value)['data'];
        var result = TransactionModel.fromJson(data);
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getTopUpProducts({
    required String countryId,
    required String mobileNo,
    required String type,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'get/topUp/Products',
        body: {
          'country_id': countryId,
          'mobile_no': mobileNo,
          'type': type,
        },
        isFormData: true,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value)['data'];
        var result = ProductResponse.fromJson(data);
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getDashboardHistory() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/dashboard/history',
      );

      if (response is SuccessState) {
        var json = jsonDecode(response.value)['data'];
        var data = TransactionHistoryModel.fromJson(json);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getMoneyRequest() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/money/request',
      );

      if (response is SuccessState) {
        var json = jsonDecode(response.value)['data'];
        var data = BankModelDetail.fromJson(json);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getPolicy() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'get/siopay/info',
      );

      if (response is SuccessState) {
        var json = jsonDecode(response.value);
        var data = PolicyLinkResponse.fromJson(json);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getExchangeCalculate({
    required String countryId,
    required String currencyId,
    required String amount,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'transaction/exchange/calculate',
        body: {
          'country_id': countryId,
          'currency_id': currencyId,
          'amount': amount,
        },
        isFormData: true,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        var result = ExchangeRateResponse.fromJson(data);
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> sendMoneyRequest({
    required String base64File,
    required String amount,
    required String bankDetailId,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'psot/money/request',
        body: {
          'reciept_attachment': base64File,
          'amount': amount,
          'bank_detail_id': bankDetailId,
        },
        isFormData: true,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> feedbackrequest({
    String? base64File,
    required String name,
    required String email,
    required String subject,
    required String comments,
    required int rating,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'feedback',
        body: {
          'image': base64File,
          'name': name,
          'email': email,
          'subject': subject,
          'message': comments,
          'rating': rating.toString(),
        },
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getNetworkRates({
    required int countryId,
    required num amount,
    required int networkId,
    required String feeType,
    required String destinationAmount,
    required String exchangeRate,
    required String bank,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'channel/network/rates',
        body: {
          'country_id': countryId,
          'payment_transfer_type': "p2p",
          'amount': amount,
          'network_id': networkId,
          'fee_type': feeType,
          'destination_amount': destinationAmount,
          'exchange_rate': exchangeRate,
          'bank': bank,
        },
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        var result = TransferMoneyResponse.fromJson(data);
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> validateTransfer({
    required String walletId,
    required String serviceId,
    required String destinationPhoneCode,
    required String feeType,
    required String amountUsd,
    required String destinationCountryId,
    required String destinationCurrency,
    required String exchangeRateVal,
    required String networkId,
    required String multipleRateId,
    required String serviceRandCode,
    required String network,
    required String channel,
    required String amountInLocal,
    required String originCurrencyCode,
    required String destinationCurrencyCode,
    required String transactionFee,
    required String receivedAmount,
    required String selectedNetworkName,
    required String firstName,
    required String lastName,
    String? fatherName,
    String? beneficiaryEmail,
    required String receiptPhone,
    required String relationship,
    required String transactionReason,
    required String accountType,
    String? accountNumber,
    String? iban,
    String? bankNameInput,
    required String bankName,
    required String bankCode,
    required String bankAccount,
    String? bankNameText,
    String? bankCountryText,
    String? bankCodeText,
    String? bankBranchText,
    required String paymentType,
    String? beneficiaryId,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'psot/money/transfer',
        body: {
          'validate': false,
          'wallet_id': walletId,
          'service_id': serviceId,
          'destination_phone_code': destinationPhoneCode,
          'fee_type': feeType,
          'amount_usd': amountUsd,
          'destination_country_id': destinationCountryId,
          'destination_currency': destinationCurrency,
          'exchange_rate_val': exchangeRateVal,
          'network_id': networkId,
          'multiple_rate_id': multipleRateId,
          'service_rand_code': serviceRandCode,
          'network': network,
          'channel': channel,
          'amount_in_local': amountInLocal,
          'origin_currency_code': originCurrencyCode,
          'destination_currency_code': destinationCurrencyCode,
          'transaction_fee': transactionFee,
          'received_amount': receivedAmount,
          'selected_network_name': selectedNetworkName,
          'first_name': firstName,
          'last_name': lastName,
          if (fatherName != null) 'father_name': fatherName,
          if (beneficiaryEmail != null) 'beneficiary_email': beneficiaryEmail,
          'receipt_phone': receiptPhone,
          'relationship': relationship,
          'transection_reason': transactionReason,
          'account_type': accountType,
          if (accountNumber != null) 'account_number': accountNumber,
          if (iban != null) 'iban': iban,
          if (bankNameInput != null) 'bank_name_input': bankNameInput,
          'bank_name': bankName,
          'bank_code': bankCode,
          'bank_account': bankAccount,
          if (bankNameText != null) 'bank_name_text': bankNameText,
          if (bankCountryText != null) 'bank_country_text': bankCountryText,
          if (bankCodeText != null) 'bank_code_text': bankCodeText,
          if (bankBranchText != null) 'bank_branch_text': bankBranchText,
          'payment_type': paymentType,
          if (beneficiaryId != null) 'beneficiary_id': beneficiaryId,
        },
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  // Support Ticket Methods
  Future<NetworkResult> getSupportTickets() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'tickets',
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        print("getSupportTickets data: $data");
        var result = SupportTicketResponse.fromJson(data);

        // Return the full response data to allow proper parsing with SupportTicketResponse
        return NetworkResult.success(result);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getSupportTicketDetails(int ticketId) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.GET,
        path: 'tickets/$ticketId',
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data['ticket'] ?? data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> addTicketMessage({
    required int ticketId,
    required String message,
    List<String>? filePaths,
  }) async {
    return await Utils.tryNCatch(() async {
      Map<String, dynamic> body = {
        'message': message,
      };

      // Add files if provided
      if (filePaths != null && filePaths.isNotEmpty) {
        body['files[]'] = filePaths;
      }

      final response = await client.request(
        requestType: RequestType.POST,
        path: 'tickets/$ticketId/response',
        body: body,
        isFormData: filePaths != null && filePaths.isNotEmpty,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> submitSupportTicket({
    required String subject,
    required String description,
    required String ticketType,
    required String priority,
    var transactionId,
    List<String>? attachmentPaths,
  }) async {
    return await Utils.tryNCatch(() async {
      Map<String, dynamic> body = {};
      if (transactionId == 0) {
        body = {
          'subject': subject,
          'description': description,
          'ticket_type': ticketType,
          'priority': priority
        };
      } else {
        body = {
          'subject': subject,
          'description': description,
          'ticket_type': ticketType,
          'priority': priority,
          'transaction_id': transactionId,
        };
      }

      // Add file attachments if provided
      bool hasFiles = attachmentPaths != null && attachmentPaths.isNotEmpty;
      if (hasFiles) {
        body['files[]'] = attachmentPaths;
      }

      final response = await client.request(
        requestType: RequestType.POST,
        path: 'tickets',
        body: body,
        isFormData: hasFiles,
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  // QR Code Generation Method
  Future<NetworkResult> generateQRCode({
    required String amount,
    String? userId,
  }) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
        requestType: RequestType.POST,
        path: 'qr/generate',
        body: {
          'amount': amount,
          'currency': userId,
        },
      );

      if (response is SuccessState) {
        final data = jsonDecode(response.value);
        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }
}
