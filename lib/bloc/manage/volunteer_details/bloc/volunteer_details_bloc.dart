import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../constant/constant.dart';
import '../../../../model/volunteer_details_rep.dart';



import '../../../../service/manage/manage_api_service.dart';

part 'volunteer_details_event.dart';
part 'volunteer_details_state.dart';

class VolunteerDetailsBloc extends Bloc<VolunteerDetailsEvent, VolunteerDetailsState> {
    ManageApiService apiService;

  VolunteerDetailsBloc({required this.apiService}) : super(VolunteerDetailsState()) {
    on<VolunteerDetailsEvent>(_getVolunteerDetails);
  }
  
  Future<void> _getVolunteerDetails(
      VolunteerDetailsEvent event, Emitter<VolunteerDetailsState> emit) async {
    emit(state.copyWith(status: VolunteerDetailStatus.loading));
    Map<String, dynamic> data = {
      "event_code": eventCode,
      "volunteer_userid": event.userId,
      "log_type": event.logType
    };
    final response = await apiService.getvolunteerdetails(data).onError(
        (error, stackTrace) => emit(state.copyWith(
            status: VolunteerDetailStatus.error, errorMsg: error.toString())));
    if (response["success"] == "true") {
      final parsedResponse = VolunteerDetailsResp.fromJson(response);
      emit(state.copyWith(
        status: VolunteerDetailStatus.success,
        errorMsg: "",
        response: parsedResponse,
      ));
    } else {
      emit(state.copyWith(
        status: VolunteerDetailStatus.error,
        errorMsg: "something went wrong",
      ));
    }
  }
}
