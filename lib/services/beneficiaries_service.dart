import 'dart:convert';

import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/utils/utils.dart';

class BeneficiariesService {
  NetworkClient client = NetworkClient();

  Future<NetworkResult> getBeneficiaries(String query) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET, path: "beneficiaries$query");

      if (response is SuccessState) {
        final data = jsonDecode(response.value)['data'] as List;
        if (data.isEmpty) {
          return NetworkResult.success([]);
        }
        // Map the JSON data to Beneficiary objects
        final beneficiaries =
            data.map<Beneficiary>((e) => Beneficiary.fromJson(e)).toList();
        return NetworkResult.success(beneficiaries);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> searchBeneficiaries(
      String query, Map<String, dynamic> req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST,
          path: "beneficiaries$query",
          body: req);

      if (response is SuccessState) {
        final data = jsonDecode(response.value)['data'] as List;
        if (data.isEmpty) {
          return NetworkResult.success([]);
        }
        // Map the JSON data to Beneficiary objects
        final beneficiaries =
            data.map<Beneficiary>((e) => Beneficiary.fromJson(e)).toList();
        return NetworkResult.success(beneficiaries);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> addBeneficiary(Map<String, dynamic> req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST, path: "beneficiaries", body: req);

      if (response is SuccessState) {
        return NetworkResult.success('');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateBeneficiary(Beneficiary req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.PUT,
          path: "beneficiaries/${req.id}",
          body: req.toJson());

      if (response is SuccessState) {
        return NetworkResult.success('Successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> deleteBeneficiary(int id) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.DELETE, path: "beneficiaries/$id");

      if (response is SuccessState) {
        return NetworkResult.success('');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> addBeneficiaryBank(dynamic req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST,
          path: "beneficiary/add-beneficiary-account",
          body: req);

      if (response is SuccessState) {
        return NetworkResult.success('Successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getBeneficiaryBanks(int id) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET,
          path: "beneficiaries/bank-accounts?beneficiary_id=$id");

      if (response is SuccessState) {
        return NetworkResult.success(
            (jsonDecode(response.value)['data'] as List)
                .map<BankAccount>((e) => BankAccount.fromJson(e))
                .toList());
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> rmvBeneficiaryBank(
      int beneficiaryId, int accountId) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.DELETE,
          path:
              "beneficiaries/bank-accounts/$accountId?beneficiary_id=$beneficiaryId");

      if (response is SuccessState) {
        return NetworkResult.success('');
      } else {
        return response;
      }
    });
  }
}
