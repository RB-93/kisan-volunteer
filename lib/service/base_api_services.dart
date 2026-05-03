import 'dart:io';

abstract class BaseApiServices {
  Future<dynamic> getApi(String url);
   Future<dynamic> getApiWithHeader(String url);

  Future<dynamic> postApi(String url, Map<String, dynamic> data);
  Future<dynamic> postApiJsonEncode(String url, Map<String, dynamic> data);
  Future<dynamic> postApiWithoutDecode(String url, Map<String, dynamic> data);

  Future<dynamic> postApiWithoutData(String url);
  Future<dynamic> getApiFromJson(String url);
  Future<dynamic> multipartUpload(String url,File file);

  Future<dynamic> putApi(String url, dynamic data);


}
