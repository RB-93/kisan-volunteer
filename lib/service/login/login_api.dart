

import '../../constant/api_url.dart';
import '../base_api_services.dart';
import '../network_api_services.dart';
import 'login_api_service.dart';

class Apis implements ApiService {
  final BaseApiServices _apiServices = NetworkApiService();

  @override
  Future login(data) async {
    dynamic response =
        await _apiServices.postApiJsonEncode(ApiUrl.loginApi, data);
    return response;
  }

  @override
  Future profileDetails(data) async {
    dynamic response =
        await _apiServices.postApiJsonEncode(ApiUrl.profileDetails, data);
    return response;
  }
}
