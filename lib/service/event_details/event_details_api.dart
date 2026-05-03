import '../../constant/api_url.dart';
import '../base_api_services.dart';
import '../network_api_services.dart';
import 'event_details_api_service.dart';

class EventDetailsApi implements EventDetailsApiService {
  final BaseApiServices _apiServices = NetworkApiService();

  @override
  Future eventDetail(data) async {
    dynamic response =
        await _apiServices.postApiJsonEncode(ApiUrl.eventDetails, data);
    return response;
  }
}
