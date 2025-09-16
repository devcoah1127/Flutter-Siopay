import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/sign_in_return.dart';
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/utils/utils.dart';

class AuthService {
  AuthService();

  FlutterSecureStorage storage = const FlutterSecureStorage();
  NetworkClient client = NetworkClient();

  String token = "";

  Future<String> authToken() async {
    try {
      // Use safe Hive utility function
      final expiry =
          getHiveValue<int>(HiveKeys.settings, 'tkn_expiry', defaultValue: 0) ??
              0;

      if (expiry > 0 &&
          ((expiry - DateTime.now().millisecondsSinceEpoch) < 0)) {
        // Use safe Hive utility function for writing
        await putHiveValue(HiveKeys.cache, 'can_bio_login', false);
        return "";
      }

      var tkn = await storage.read(key: HiveKeys.authKey);
      if (tkn == null) return "";

      token = tkn;

      return tkn;
    } catch (e) {
      // If there's any error accessing Hive, return empty token
      return "";
    }
  }

  Future<bool> isSignedIn() async {
    var token = await storage.read(key: HiveKeys.authKey);

    if (token != null) return true;

    return false;
  }

  Future<NetworkResult> signIn(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "login",
          body: request);

      if (response is SuccessState) {
        SignInReturn returned = SignInReturn.fromRawJson(response.value);

        await persistData(returned);

        return response;
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> postLanguage(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: false,
          requestType: RequestType.POST,
          path: "user/language",
          body: request);

      if (response is SuccessState) {
        if (auth.token != "") {
          transferService.getPolicy();
        }
        // SignInReturn returned = SignInReturn.fromRawJson(response.value);

        // await persistData(returned);

        return response;
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> forgetPassword(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "password-reset-request",
          body: request);

      if (response is SuccessState) {
        // SignInReturn returned = SignInReturn.fromRawJson(response.value);

        // await persistData(returned);

        return response;
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> changePassword(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "password-reset-change",
          body: request);

      if (response is SuccessState) {
        // SignInReturn returned = SignInReturn.fromRawJson(response.value);

        // await persistData(returned);

        return response;
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> verifyOtp(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "password-reset-otp",
          body: request);

      if (response is SuccessState) {
        // SignInReturn returned = SignInReturn.fromRawJson(response.value);

        // await persistData(returned);

        return response;
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> signUp(dynamic request) async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "register",
          body: request);

      return response;
    });
  }

  Future<dynamic> persistData(SignInReturn data) async {
    final settingsBox = await Hive.openBox(HiveKeys.settings);
    final cacheBox = await Hive.openBox(HiveKeys.cache);

    await settingsBox.put('tkn_expiry',
        DateTime.now().add(const Duration(hours: 3)).millisecondsSinceEpoch);
    await cacheBox.put('can_bio_login', true);

    await storage.write(key: HiveKeys.authKey, value: data.token);
    token = data.token;
    await userService.updateUserDetails(data.userDetails);
  }

  Future<NetworkResult> refreshToken() async {
    return await Utils.tryNCatch(() async {
      String tkn = await authToken();
      final response = await client.request(
          isBasicAuth: true,
          requestType: RequestType.POST,
          path: "auth/refresh-token.php",
          body: {"jwt": tkn});

      if (response is SuccessState) {
        String tkn = json.decode(response.value)['jwt'].toString();

        await storage.write(key: HiveKeys.authKey, value: tkn);

        return NetworkResult<String>.success("Token Refreshed");
      } else {
        return response;
      }
    });
  }

  Future<void> signOut() async {
    await Hive.box(HiveKeys.cache).put('can_bio_login', false);
    token = '';
    auth.token = '';
    Hive.box(HiveKeys.cache).put(HiveKeys.authKey, null);
    Hive.box(HiveKeys.cache).put(HiveKeys.usrDetKey, null);

    await storage.deleteAll();
    Hive.deleteFromDisk();
  }

  Future<NetworkResult> getDocTypes() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET, path: "kyc/document-types");

      if (response is SuccessState) {
        return NetworkResult.success(jsonDecode(response.value)['data']);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getAddressType() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET, path: 'kyc/proof-of-address-types');

      if (response is SuccessState) {
        return NetworkResult.success(jsonDecode(response.value)['data']);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> getwalletRequest() async {
    return await Utils.tryNCatch(() async {
      final response = await client.request(
          requestType: RequestType.GET, path: 'refresh/balance');

      if (response is SuccessState) {
        return NetworkResult.success(jsonDecode(response.value));
      } else {
        return response;
      }
    });
  }
}
