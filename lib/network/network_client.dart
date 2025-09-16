import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:siopay/common.dart';
import 'package:siopay/models/network_message.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/res/strings.dart';
import '../main.dart';
import '../pages/auth/login_page.dart';
import 'network_result.dart';

class NetworkClient {
  static const String _baseUrl = Strings.baseUrl;
  late Client _client;
  final storage = const FlutterSecureStorage();

  NetworkClient() {
    _client = Client();
  }

  Future<NetworkResult> request({
    required RequestType requestType,
    bool isBasicAuth = false,
    required String path,
    dynamic body,
    bool isFormData = false,
  }) async {
    var token = auth.token;
    Uri url = Uri.parse('$_baseUrl/$path');
    String basic = base64Encode(utf8.encode('abc:12345'));

    Map<String, String> headers = {
      // "Accept": "application/json",
      "Content-Type": "application/x-www-form-urlencoded",
      "Authorization": isBasicAuth ? "Basic $basic" : "Bearer $token"
    };

    print(headers);

    // try {
    Response response;
    print(url);

    print(body);
    if (isFormData && requestType == RequestType.POST) {
      var req = MultipartRequest('POST', url)..headers.addAll(headers);

      // Add regular fields and files
      for (var entry in body.entries) {
        String key = entry.key;
        var value = entry.value;

        if (key == 'files[]' && value is List<String>) {
          // Handle file uploads
          for (String filePath in value) {
            req.files
                .add(await http.MultipartFile.fromPath('files[]', filePath));
          }
        } else {
          // Add regular form fields
          req.fields[key] = value.toString();
        }
      }

      var streamed = await req.send();
      response = await Response.fromStream(streamed);
    } else {
      headers["Content-Type"] = "application/json";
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
      }
    }

    if (response.statusCode == 401) {
      await auth.signOut();

      navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );

      return NetworkResult.error('Session expired. Please login again.');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return NetworkResult.success(response.body);
    } else if (response.statusCode == 429) {
      return NetworkResult.error(response.reasonPhrase);
    } else if (response.statusCode == 400) {
      try {
        final decoded = json.decode(response.body);
        if (decoded is Map && decoded.containsKey('errors')) {
          // Get the first error message from the errors map
          final errors = decoded['errors'];
          if (errors is Map && errors.isNotEmpty) {
            final firstKey = errors.keys.first;
            final firstErrorList = errors[firstKey];
            if (firstErrorList is List && firstErrorList.isNotEmpty) {
              return NetworkResult.error(firstErrorList.first);
            }
          }
        }
        // fallback to message if present
        if (decoded is Map && decoded.containsKey('message')) {
          return NetworkResult.error(decoded['message']);
        }
        return NetworkResult.error(response.reasonPhrase);
      } catch (e) {
        return NetworkResult.error(response.reasonPhrase);
      }
    } else {
      return NetworkResult.error(NetworkMessage.fromRawJson(response.body).msg);
    }
    // } on SocketException {
    //   return NetworkResult.error(Strings.nwe);
    // } on Exception(e){
    //   return NetworkResult.error(Strings.sw(1001));
    // }
  }
}
