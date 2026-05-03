import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../constant/Environment.dart';
import '../constant/constant.dart';

class KisanApiClient {
  static final KisanApiClient _singleton = KisanApiClient._internal();
  factory KisanApiClient() => _singleton;

  KisanApiClient._internal();
  //String? authenticationToken;

  Map<String, String> _getHeaders(
      {String contentType = "application/json",
      String accept = "application/json"}) {
    var headers = {
      'Content-Type': contentType,
      'Accept': accept,
      "User-Agent": userAgent,
    };

    if (token != null && token.isNotEmpty) {
      // QA debug token
      // authenticationToken = "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjoyNzg5NSwiZW1haWwiOiJrYXNob2tuQG1haWxpbmF0b3IuY29tIiwidXNlcm5hbWUiOiI1MTUyOTUxNjA3OTM3OTI5IiwiZXhwIjoxNjIzNTk0ODUyLCJvcmlnX2lhdCI6MTYwODA0Mjg1Miwic2Vzc2lvbl9pZCI6IjI4NGU0MTM4LWMwMmQtNDA0Ni1hNzNhLWFhZjZhZjY5OTIzMyJ9.iDm8_j_fEnokb0mIwnlOfCwivzzdfk3dDTXp9Yj9BJ4";
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data,
      [showLoader = true]) async {
    var payload = jsonEncode(data);
    print(payload);
    var response = await http.post(Uri.parse("${Environment.apiHost}$endpoint"),
        headers: _getHeaders(), body: payload);
    return _handleResponse(response);
  }

  Future<dynamic> get(String endpoint, Map<String, String> queryParams,
      [showLoader = true]) async {
    String queryString = Uri(queryParameters: queryParams).query;

    var response = await http.get(
        Uri.parse("${Environment.apiHost}$endpoint?$queryString"),
        headers: _getHeaders());
    return _handleResponse(response);
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data,
      [showLoader = true]) async {
    try {
      var payload = jsonEncode(data);
      var response = await http.put(
        Uri.parse("${Environment.apiHost}$endpoint"),
        headers: _getHeaders(),
        body: payload,
      );
      return _handleResponse(response);
    } catch (_) {
      throw "Something went wrong, please try again";
    }
  }

  Future<dynamic> multipartUpload(String endpoint, File file,
      [showLoader = true]) async {
    try {
      var request = new http.MultipartRequest(
          "POST", Uri.parse("${Environment.apiHost}$endpoint"));

      request.headers.addAll(_getHeaders(contentType: "multipart/form-data"));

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
}
