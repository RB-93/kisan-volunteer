import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../constant/constant.dart';
import 'base_api_services.dart';

class NetworkApiService implements BaseApiServices {
  static final NetworkApiService _singleton = NetworkApiService._internal();
  factory NetworkApiService() => _singleton;
  NetworkApiService._internal();

//how to assign the token
  @override
  Future<dynamic> getApiWithHeader(String url) async {
    if (kDebugMode) {
      print(url);
    }
    dynamic responseJson;
    try {
      final Map<String, String> headers = {
        "Content-Type": "application/json",
        'Accept': 'application/json',
        "User-Agent": userAgent,
        if (token != null) "Authorization": "Bearer $token"
      };

      if (kDebugMode) {
        print(headers);
      }

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 20));
      print(response);
      if (response != null) {
        responseJson = returnResponse(response);
      } else {
        print('');
      }
    } catch (e) {
      print(e);
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  @override
  Future<dynamic> getApi(String url) async {
    if (kDebugMode) {
      print(url);
    }
    dynamic responseJson;
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
      responseJson = returnResponse(response);
      print(responseJson);
    } catch (e) {
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  @override
  Future<dynamic> postApi(String url, Map<String, dynamic> data) async {
    // var payload = jsonEncode(data);
    if (kDebugMode) {
      print(url);
    }

    dynamic responseJson;
    try {
      final Map<String, String> headers = {
        'Accept': 'application/json',
        "User-Agent": userAgent,
        if (token != null) "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
        print(data);
      }

      final Response response =
          await post(Uri.parse(url), body: data, headers: headers);
      responseJson = returnResponse(response);
    } catch (e) {
      print(e);
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  @override
  Future<dynamic> postApiJsonEncode(
      String url, Map<String, dynamic> data) async {
    if (kDebugMode) {
      print(url);
      print(data);
    }
    var payload = jsonEncode(data);
    dynamic responseJson;
    try {
      final Map<String, String> headers = {
        "Content-Type": "application/json",
        'Accept': 'application/json',
        "User-Agent": userAgent,
        if (token != null && token != "") "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
      }

      final Response response =
          await post(Uri.parse(url), body: payload, headers: headers);
      responseJson = returnResponse(response);
    } catch (e) {
      print(e);
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  @override
  Future<dynamic> postApiWithoutDecode(
      String url, Map<String, dynamic> data) async {
    if (kDebugMode) {
      print(url);
      print(data);
    }
    var payload = jsonEncode(data);
    dynamic responseJson;
    try {
      final Map<String, String> headers = {
        "Content-Type": "application/json",
        'Accept': 'application/json',
        "User-Agent": userAgent,
        if (token != null) "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
      }

      final Response response =
          await post(Uri.parse(url), body: payload, headers: headers);
      responseJson = response;
    } catch (e) {
      print(e);
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  @override
  Future<dynamic> postApiWithoutData(String url) async {
    if (kDebugMode) {
      print(url);
    }

    dynamic responseJson;
    try {
      final Map<String, String> headers = {
        'Accept': 'application/json',
        "User-Agent": userAgent,
        if (token != null) "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
      }

      final Response response = await post(Uri.parse(url), headers: headers);
      responseJson = returnResponse(response);
    } catch (e) {
      print(e);
      rethrow;
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }

  /// Parses the [response] and returns the corresponding JSON data.
  ///
  /// Throws a [FetchDataException] with the appropriate error message if the response status code is not successful.
  dynamic returnResponse(http.Response response) {
    if (kDebugMode) {
      print(response.statusCode);
      print(response.body);
    }

    switch (response.statusCode) {
      case 200:
        dynamic responseJson = json.decode(utf8.decode(response.bodyBytes));
        return responseJson;
      case 400:
        dynamic responseJson = json.decode(utf8.decode(response.bodyBytes));
        return responseJson;
      case 401:
        dynamic responseJson = json.decode(utf8.decode(response.bodyBytes));
        return responseJson;
      case 302:
        // dynamic responseJson = json.decode(utf8.decode(response.bodyBytes));
        // print(responseJson);
        String responsebody = response.body.toString();
        String responsebodybites = response.bodyBytes.toString();

        return {};

      default:
        dynamic responseJson = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(
            'status code: ${response.statusCode}\n${responseJson["message"]}');
    }
  }

  @override
  Future<dynamic> getApiFromJson(String url) async {
    if (kDebugMode) {
      print(url);
    }

    dynamic responseJson;
    try {
      final response = await get(Uri.parse(url));
      responseJson = returnResponse(response);
    } catch (e) {
      print(e);
      rethrow;
    }

    return responseJson;
  }

  @override
  Future<dynamic> multipartUpload(String url, File file) async {
    if (kDebugMode) {
      print(url);
    }

    try {
      final Map<String, String> headers = {
        'Accept': 'application/json',
        "User-Agent": userAgent,
        'Content-Type': "multipart/form-data",
        if (token != null) "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
      }

      var request = http.MultipartRequest("POST", Uri.parse(url));

      request.headers.addAll(headers);

      request.files.add(await http.MultipartFile.fromPath('myfile', file.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (_) {
      throw "Something went wrong, please try again";
    }
  }

  _handleResponse(http.Response response) {
    if (response.statusCode == 404) return null;

    dynamic jsonResponse = json.decode(utf8.decode(response.bodyBytes));
    if (response.statusCode == HttpStatus.ok &&
        (response.body.isEmpty ||
            jsonResponse["success"].toString().toLowerCase() == "true"))
      return jsonResponse;

    if (jsonResponse != null) {
      if (jsonResponse['message'] != null) throw jsonResponse['message'];
      throw jsonResponse.toString();
    } else
      throw "Something went wrong, please try again";
  }

  @override
  Future<dynamic> putApi(String url, dynamic data) async {
    if (kDebugMode) {
      print(url);
    }

    dynamic responseJson;
    try {
      var data1 = data.toJson();
      var payload = jsonEncode(data1);
      final Map<String, String> headers = {
        'Accept': 'application/json',
        'Content-Type': "application/json",
        "User-Agent": userAgent,
        if (token != null) "Authorization": "Bearer $token"
      };
      if (kDebugMode) {
        print(headers);
        print(payload);
      }

      final Response response =
          await put(Uri.parse(url), body: payload, headers: headers);
      responseJson = _handleResponse(response);
    } catch (e) {
      throw "Something went wrong, please try again";
    }

    if (kDebugMode) {
      print(responseJson);
    }
    return responseJson;
  }
}
