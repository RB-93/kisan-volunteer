import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/enums.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'mark_attended_event.dart';
part 'mark_attended_state.dart';

class MarkAttendedBloc extends Bloc<MarkAttendedEvent, MarkAttendedState> {
  IssueBadgeApiService apiService;
  MarkAttendedBloc({required this.apiService}) : super(MarkAttendedState()) {
    on<MarkAttended>(_markAttended);
  }

  Future<FutureOr<void>> _markAttended(
      MarkAttended event, Emitter<MarkAttendedState> emit) async {
    emit(MarkAttendedState(status: MarkAttendedStatus.loading));
    Map<String, dynamic> data = {
      "badge_code": event.badgeCode,
      "event_code": eventCode,
      "source": source,
    };
    try {
      final response = await apiService.markAttended(data);

      if (response.statusCode == 200) {
        emit(state.copyWith(
            status: MarkAttendedStatus.success, issueType: IssueType.scan));
      } else if (response.statusCode == 400) {
        if (response.body['response_code'] == 5001) {
          emit(state.copyWith(
            status: MarkAttendedStatus.success,
            issueType: IssueType.scanFailed,
            errorMessage: response.body['message'],
          ));
        }
        else {
           emit(state.copyWith(
            status: MarkAttendedStatus.success,
            issueType: IssueType.scanFailed,
            errorMessage: response.body['message'],
          ));

        }
        
      } else {
        emit(state.copyWith(
          status: MarkAttendedStatus.success,
          issueType: IssueType.scanFailed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: MarkAttendedStatus.success,
          issueType: IssueType.scanFailed,
          errorMessage: e.toString()));
    }
  }
}
