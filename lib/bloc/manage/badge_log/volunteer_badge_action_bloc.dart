import 'dart:convert';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;


import '../../../constant/constant.dart';
import '../../../model/volunteer_list_response.dart';
import '../../../service/manage/manage_api_service.dart';
import 'volunteer_badge_action_state.dart';

part 'volunteer_badge_action_event.dart';

class VolunteerBadgeActionBloc
    extends Bloc<VolunteerBadgeActionEvent, VolunteerBadgeActionState> {
  final ManageApiService apiService;
  VolunteerBadgeActionBloc({required this.apiService})
      : super(const VolunteerBadgeActionState()) {
    on<VolunteerBadgeActionEvent>(_onPerformVolunteerBadgeAction);
  }

  Future<void> _onPerformVolunteerBadgeAction(
    VolunteerBadgeActionEvent event,
    Emitter<VolunteerBadgeActionState> emit,
  ) async {
    emit(VolunteerBadgeActionState(status: VolunteerBadgeStatus.loading));
    late String badgeTypeStr;

    switch (event.badgeType) {
      case BadgeType.single:
        badgeTypeStr = 'single';
        break;
      case BadgeType.multi:
        badgeTypeStr = 'multi';
        break;
      case BadgeType.exhibition:
        badgeTypeStr = 'exhibitor';
        break;
      case BadgeType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }

    Map<String, dynamic> data = {
      "event_code": eventCode,
      "to_volunteer_userid": event.userId.toString(),
      "type": event.badgeAction == BadgeAction.allot ? "allot" : "collect",
      "log": [
        {"badge_type": badgeTypeStr, "count": event.count}
      ]
    };

    final response = await apiService.addvoluntterbadgelog(data).onError(
        (error, stackTrace) => emit(state.copyWith(
            status: VolunteerBadgeStatus.error, errorMsg: error.toString())));

    if (response.statusCode == 200) {
    final decoded = json.decode(response.body);

    if (decoded['response_code'] == 0) {
      final volunteer = VolResponse.fromJson(decoded['data']);

      emit(state.copyWith(
        status: VolunteerBadgeStatus.success,
        updatedVolunteer: volunteer,
        errorMsg: '',
      ));
    } else {
      emit(state.copyWith(
          status: VolunteerBadgeStatus.error,
          errorMsg: decoded['message'] ?? 'Something went wrong'));
    }
    } else {
      log(response.body);
      emit(state.copyWith(
          status: VolunteerBadgeStatus.error,
          errorMsg: 'Status Code: ${response.statusCode}'));
    }
  }
}

enum BadgeAction { allot, collect, none }

enum BadgeType { single, multi, exhibition, none }
