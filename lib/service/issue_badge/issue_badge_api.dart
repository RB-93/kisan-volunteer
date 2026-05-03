import '../../constant/api_url.dart';
import '../base_api_services.dart';
import '../network_api_services.dart';
import 'issue_badge_api_service.dart';

class IssueBadgeApi implements IssueBadgeApiService {
  final BaseApiServices _apiServices = NetworkApiService();

  @override
  Future onsiteIssueBadge(data) async {
    dynamic response =
        await _apiServices.postApiJsonEncode(ApiUrl.issueOnsiteBadge, data);
    return response;
  }

  @override
  Future scanTicket(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.scanTicket, data);
    return response;
  }

  @override
  Future onlineIssueBadge(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.issueOnlineBadge, data);
    return response;
  }

  @override
  Future markAttended(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.markAttended, data);
    return response;
  }

  @override
  Future scanBadge(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.scanBadge, data);
    return response;
  }

  @override
  Future exitScan(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.exitScan, data);
    return response;
  }

  @override
  Future disconnect(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.disconnect, data);
    return response;
  }

  @override
  Future getSupport(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.getSupport, data);
    return response;
  }
  @override
  Future upgradeTicket(data) async {
    dynamic response =
        await _apiServices.postApiWithoutDecode(ApiUrl.upgradeTicket, data);
    return response;
  }
}
