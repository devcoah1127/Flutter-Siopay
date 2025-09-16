import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/user.dart';
import 'package:siopay/network/file_service.dart';
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/utils/utils.dart';

class UserService {
  NetworkClient client = NetworkClient();
  FlutterSecureStorage storage = const FlutterSecureStorage();

  late ValueNotifier<UserDetails> user;

  late UserDetails userDetails;

  UserService();

  initUserDetails() async {
    var str = await storage.read(key: HiveKeys.usrDetKey);

    if (str != null) {
      userDetails = UserDetails.fromJson(json.decode(str));
      user = ValueNotifier(userDetails);
    }
  }

  refresh() async {
    await initUserDetails();
  }

  Future<void> updateUserDetails(UserDetails request) async {
    await storage.write(
        key: HiveKeys.usrDetKey, value: jsonEncode(request.toJson()));

    userDetails = request;
    user = ValueNotifier(userDetails);
  }

  Future<NetworkResult> getKycStatus() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET,
          path: "user-kyc-status/${userDetails.id}");

      if (response is SuccessState) {
        var fetched = KycStatus.fromJsn(jsonDecode(response.value)['data']);
        // fetched.data = {};
        if (fetched.data["info"] != null) {
          var data = jsonDecode(fetched.data["info"]);
          userDetails.firstname = data['firstname'] ?? data['name'];
          userDetails.lastname = data['lastname'] ?? data['lname'];
          userDetails.phone = data['phone'];
          userDetails.email = data['email'];
        }

        var persistedJsn = getHiveValue(HiveKeys.cache, 'kyc_status');

        // if (persistedJsn != null) {
        //   var local =
        //       KycStatus.fromJsn(getHiveValue(HiveKeys.cache, 'kyc_status'));

        //   fetched.data = local.data;
        // }

        await putHiveValue(HiveKeys.cache, 'kyc_status', fetched.toJson());

        return NetworkResult.success(fetched);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycInfo(dynamic req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST,
          path: "kyc/personal-information",
          body: req);

      if (response is SuccessState) {
        userService.getKycStatus();
        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateIdInfo(dynamic req) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST,
          path: "identification/information",
          body: req);

      if (response is SuccessState) {
        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycApplicantId(String id) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.POST,
          path: "kyc/set-external-id",
          body: {'applicant_id': id});

      if (response is SuccessState) {
        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycSelfie(File file) async {
    return await Utils.tryNCatch(() async {
      final response = await FileService().fileUploadMultipart(
        files: [
          /*{
          'key': 'selfie',
          'file': file
        }*/
        ],
        urlPath: 'kyc/selfie',
      );

      if (response is SuccessState) {
        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }
}
