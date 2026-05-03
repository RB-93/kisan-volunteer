
import '../../constant/api_url.dart';
import '../base_api_services.dart';
import '../network_api_services.dart';
import 'manage_api_service.dart';

class ManageApi implements ManageApiService {
  final BaseApiServices _apiServices = NetworkApiService();

  @override
  Future addvoluntterbadgelog(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.volunteerBadgeLog, data);
    return response;
  }

  @override
  Future getvolunteerdetails(data) async {
    dynamic response = await _apiServices.postApiWithoutDecode(
        ApiUrl.getVolunteerDetailsUrl, data);
    return response;
  }

  @override
  Future getvolunteerlist(data) async {
    dynamic response =
        await _apiServices.postApiJsonEncode(ApiUrl.getVolunteerListUrl, data);
    return response;
  }
}
