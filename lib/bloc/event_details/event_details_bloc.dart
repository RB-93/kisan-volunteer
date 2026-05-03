import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../model/event_info.dart';
import '../../constant/constant.dart';
import '../../model/event_info.dart';
import '../../service/event_details/event_details_api_service.dart';
part 'event_details_event.dart';
part 'event_details_state.dart';

class EventDetailsBloc extends Bloc<EventDetailsEvent, EventDetailsState> {
  EventDetailsApiService apiService;

  EventDetailsBloc({required this.apiService}) : super(EventDetailsState()) {
    on<EventDetailsEvent>(_eventDetails);
  }

  Future<FutureOr<void>> _eventDetails(
      EventDetailsEvent event, Emitter<EventDetailsState> emit) async {
    emit((state).copyWith(status: EventDetailsStatus.loading));
    Map<String, dynamic> data = {
      "event_code": eventCode,
      "for": "visitor",
    };
    final response = await apiService.eventDetail(data).onError(
        (error, stackTrace) => emit((state).copyWith(
            status: EventDetailsStatus.error, errorMsg: error.toString())));
    if (response["success"] == "true") {
      EventInfo eventInfo = EventInfo.fromJson(response["data"]["event_info"]);
      emit(state.copyWith(
        eventInfo: eventInfo,
        status: EventDetailsStatus.success,
        errorMsg: "",
      ));
    } else {
      emit((state).copyWith(
        status: EventDetailsStatus.error,
        errorMsg: "something went wrong",
      ));
    }
  }
}
