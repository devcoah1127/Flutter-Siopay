import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:siopay/common.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/res/strings.dart';

typedef OnDownloadProgressCallback = void Function(
    int receivedBytes, int totalBytes);
typedef OnUploadProgressCallback = void Function(int sentBytes, int totalBytes,
    {String? taskId});

class FileService {
  static bool trustSelfSigned = true;

  static HttpClient getHttpClient() {
    HttpClient httpClient = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..badCertificateCallback =
          ((X509Certificate cert, String host, int port) => trustSelfSigned);

    return httpClient;
  }

  Future<NetworkResult> fileUploadMultipart(
      {required List<Map<String, dynamic>> files,
      OnUploadProgressCallback? onUploadProgress,
      required String urlPath,
      String? taskId,
      Map<String, String>? field,
      bool dsUpload = false}) async {
    try {
      var token = auth.token;

      final url = '${dsUpload ? Strings.dsApiUrl : Strings.baseUrl}/$urlPath';

      final httpClient = getHttpClient();
      final request = await httpClient.postUrl(Uri.parse(url));

      int byteCount = 0;

      var requestMultipart = http.MultipartRequest("POST", Uri.parse(url));

      for (var f in files) {
        requestMultipart.files
            .add(await http.MultipartFile.fromPath(f['key'], f['file'].path));
      }

      if (field != null) {
        requestMultipart.fields.addAll(field);
      }

      var msStream = requestMultipart.finalize();

      var totalByteLength = requestMultipart.contentLength;

      request.contentLength = totalByteLength;
      String contentTypeHeader =
          '${requestMultipart.headers[HttpHeaders.contentTypeHeader]}';

      request.headers.set(HttpHeaders.contentTypeHeader, contentTypeHeader);

      if (dsUpload) {
        request.headers.set("ds-api-token", Strings.dsApiKey);
      } else {
        request.headers.set("Authorization", "Bearer $token");
      }

      Stream<List<int>> streamUpload = msStream.transform(
        StreamTransformer.fromHandlers(
          handleData: (data, sink) {
            sink.add(data);

            byteCount += data.length;

            if (onUploadProgress != null) {
              onUploadProgress(byteCount, totalByteLength, taskId: taskId);
            }
          },
          handleError: (error, stack, sink) {
            throw error;
          },
          handleDone: (sink) {
            sink.close();
            // UPLOAD DONE;
          },
        ),
      );

      await request.addStream(streamUpload);

      final httpResponse = await request.close();

      String networkResponse = await readResponseAsString(httpResponse);

      var statusCode = httpResponse.statusCode;

      if (statusCode ~/ 100 != 2) {
        var errorResponse = jsonDecode(networkResponse);

        if (errorResponse['errors'] is List) {
          return NetworkResult.error(errorResponse['errors'].first['message']);
        } else {
          return NetworkResult.error(errorResponse['message']);
        }
      } else {
        return NetworkResult.success(networkResponse);
      }
    } on FormatException {
      return NetworkResult.error(Strings.sw(1003));
    } on SocketException {
      return NetworkResult.error(Strings.nwe);
    } on Exception {
      return NetworkResult.error(Strings.sww);
    }
  }

  static Future<String> readResponseAsString(HttpClientResponse response) {
    var completer = Completer<String>();
    var contents = StringBuffer();
    response.transform(utf8.decoder).listen((String data) {
      contents.write(data);
    }, onDone: () => completer.complete(contents.toString()));
    return completer.future;
  }
}
