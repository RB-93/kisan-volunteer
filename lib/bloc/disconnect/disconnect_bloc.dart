import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/enums.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'disconnect_event.dart';
part 'disconnect_state.dart';

class DisconnectBloc extends Bloc<DisconnectEvent, DisconnectState> {
  IssueBadgeApiService apiService;
  DisconnectBloc({required this.apiService}) : super(DisconnectState()) {
    on<Disconnect>(_disconnect);
  }

  Future<FutureOr<void>> _disconnect(
      Disconnect event, Emitter<DisconnectState> emit) async {
    emit(DisconnectState(status: DisconnectStatus.loading));
    Map<String, dynamic> data = {
      "badge_code": event.badgeCode,
      "event_code": eventCode,
      "source": source
    };
    try {
      final response = await apiService.disconnect(data);

      if (response.statusCode == 200) {
        emit(state.copyWith(
          status: DisconnectStatus.success,
          issueType: IssueType.disconnectBadgeSuccess,
        ));
      } else if (response.statusCode == 400) {
        final decoded = jsonDecode(response.body);

        if (decoded['response_code'] == 5003) {
          emit(state.copyWith(
            status: DisconnectStatus.success,
            issueType: IssueType.disconnectAlreadyUsed,
            errorMessage: decoded['message'],
          ));
        } else if (decoded['response_code'] == 5002) {
          emit(state.copyWith(
            status: DisconnectStatus.success,
            issueType: IssueType.notTicketNumber,
            errorMessage: decoded['message'],
          ));
        } else {
          emit(state.copyWith(
            status: DisconnectStatus.success,
            issueType: IssueType.disconnectBadgeFailure,
            errorMessage: decoded['message'],
          ));
        }
      } else {
        emit(state.copyWith(
          status: DisconnectStatus.success,
          issueType: IssueType.disconnectBadgeFailure,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: DisconnectStatus.success,
          issueType: IssueType.disconnectBadgeFailure,
          errorMessage: e.toString()));
    }
  }
}
