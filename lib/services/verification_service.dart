import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/network_message.dart';
import 'package:siopay/network/file_service.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/network/request_type_exception.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/common.dart';

class DSVerificationService {
  final Client _client = Client();
  late KycStatus kycStatus;

  DSVerificationService() {
    getKycStatus();
  }

  Future<NetworkResult> _request(
      {required RequestType requestType,
      bool isBasicAuth = false,
      required String path,
      dynamic body}) async {
    Response response;

    Uri url = Uri.parse('${Strings.dsApiUrl}/$path');

    Map<String, String> headers = {
      "Content-Type": "application/json",
      "ds-api-token": Strings.dsApiKey
    };

    try {
      switch (requestType) {
        case RequestType.GET:
          response = await _client.get(url, headers: headers);
          break;
        case RequestType.POST:
          response = await _client.post(url,
              headers: headers, body: json.encode(body));

          break;
        case RequestType.PUT:
          response =
              await _client.put(url, headers: headers, body: json.encode(body));

          break;
        case RequestType.DELETE:
          response = await _client.delete(url, headers: headers);

          break;
        default:
          return throw RequestTypeNotFoundException(
              "The HTTP request method is not found");
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return NetworkResult.success(response.body);
      } else {
        var errorResponse = jsonDecode(response.body);

        if (errorResponse is List) {
          return NetworkResult.error(errorResponse.first['message']);
        } else {
          return NetworkResult.error(errorResponse['message']);
        }
      }
    } on SocketException {
      return NetworkResult.error(Strings.nwe);
    } on Exception catch (_) {
      return NetworkResult.error(Strings.sw(1001));
    }
  }

  Future<NetworkResult> getKycStatus() async {
    var data = getHiveValue(HiveKeys.cache, 'kyc_status');

    if (data == null) {
      kycStatus = KycStatus(
          applicantId: null,
          info: false,
          selfie: false,
          identity: false,
          address: false,
          completed: false,
          rejected: false,
          reason: null,
          data: {});
    } else {
      kycStatus = KycStatus.fromJsn(data);
    }

    return NetworkResult.success(kycStatus);
  }

  Future<NetworkResult> updateKycInfo(dynamic req, String? id) async {
    return await Utils.tryNCatch(() async {
      final response = await _request(
          requestType: RequestType.POST,
          path: "applicants${id == null ? '' : '/$id'}",
          body: req);

      if (response is SuccessState) {
        if (id == null) {
          var data = jsonDecode(response.value);
          kycStatus.applicantId = data['id'];
        }

        kycStatus.data['info'] = req;
        kycStatus.data['initiated'] = DateTime.now().millisecondsSinceEpoch;

        await putHiveValue(HiveKeys.cache, 'kyc_status', kycStatus.toJson());

        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> kycCreateVerification(dynamic req) async {
    return await Utils.tryNCatch(() async {
      final response = await _request(
          requestType: RequestType.POST, path: "verifications", body: req);

      if (response is SuccessState) {
        var data = jsonDecode(response.value);

        kycStatus.info = true;
        kycStatus.data['verification_id'] = data['id'];
        kycStatus.data['verification_url_id'] = data['verification_url_id'];

        await putHiveValue(HiveKeys.cache, 'kyc_status', kycStatus.toJson());

        return NetworkResult.success(data);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> kycProceedVerification() async {
    return await Utils.tryNCatch(() async {
      final response = await _request(
          requestType: RequestType.POST,
          path: "verifications/${kycStatus.data['verification_id']}/proceed");

      if (response is SuccessState) {
        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycSelfie(
      File file, Map<String, String> data) async {
    return await Utils.tryNCatch(() async {
      final response = await FileService().fileUploadMultipart(
          files: [
            {
              'key': 'file',
              'file': file,
            }
          ],
          field: data,
          urlPath: 'upload/${kycStatus.applicantId}',
          dsUpload: true);

      if (response is SuccessState) {
        String url = file.path;

        kycStatus.data['selfie'] = url;
        kycStatus.selfie = true;

        await Hive.box(HiveKeys.cache).put('kyc_status', kycStatus.toJson());

        return NetworkResult.success(url);
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycID(File file, Map<String, String> data) async {
    return await Utils.tryNCatch(() async {
      final response = await FileService().fileUploadMultipart(
          files: [
            {
              'key': 'file',
              'file': file,
            }
          ],
          field: data,
          urlPath: 'upload/${kycStatus.applicantId}',
          dsUpload: true);

      if (response is SuccessState) {
        //var d = jsonDecode(response.value);
        //"${Strings.dsApiUrl}/documents/${data['document_id']}";

        kycStatus.data[data['side'] == 'front'
            ? 'document_front'
            : 'document_back'] = file.path;
        kycStatus.data['document_type'] = data['document_type'];
        kycStatus.identity = true;

        await Hive.box(HiveKeys.cache).put('kyc_status', kycStatus.toJson());

        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }

  Future<NetworkResult> updateKycPOA(
      File file, Map<String, String> data) async {
    return await Utils.tryNCatch(() async {
      final response = await FileService().fileUploadMultipart(
          files: [
            {
              'key': 'file',
              'file': file,
            }
          ],
          field: data,
          urlPath: 'upload/${kycStatus.applicantId}',
          dsUpload: true);

      if (response is SuccessState) {
        var data = jsonDecode(response.value);

        kycStatus.data['proof_of_address'] = file.path;
        kycStatus.data['proof_of_address_type_id'] = data['document_type'];
        kycStatus.address = true;

        await Hive.box(HiveKeys.cache).put('kyc_status', kycStatus.toJson());

        return NetworkResult.success('successful');
      } else {
        return response;
      }
    });
  }
}
