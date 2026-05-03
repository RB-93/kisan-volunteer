import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'issue_online_badge_event.dart';
part 'issue_online_badge_state.dart';

class IssueOnlineBadgeBloc
    extends Bloc<IssueOnlineBadgeEvent, IssueOnlineBadgeState> {
  IssueBadgeApiService apiService;
  IssueOnlineBadgeBloc({required this.apiService})
      : super(IssueOnlineBadgeState()) {
    on<IssueOnlineBadge>(_issueOnlineBadge);
  }

  Future<FutureOr<void>> _issueOnlineBadge(
      IssueOnlineBadge event, Emitter<IssueOnlineBadgeState> emit) async {
    emit(IssueOnlineBadgeState(status: IssueOnlineBadgeStatus.loading));
    Map<String, dynamic> data = {
      "ticket_code": event.ticketCode,
      "badge_code": event.badgeCode,
      "event_code": eventCode,
      "source": source,
      "image_url": event.imageUrl,
    };
    try {
      final response = await apiService.onlineIssueBadge(data);

      if (response.statusCode == 200) {
        emit(state.copyWith(
            status: IssueOnlineBadgeStatus.success,
            issueType: IssueType.issued));
      } else if (response.statusCode == 400) {
        final decoded = jsonDecode(response.body); // <-- FIX

        if (decoded['response_code'] == 5001) {
          emit(state.copyWith(
            status: IssueOnlineBadgeStatus.success,
            issueType: IssueType.badgeAlreadyIsued,
            errorMessage: decoded['message'],
          ));
        }
        if (decoded['response_code'] == 5003) {
          emit(state.copyWith(
            status: IssueOnlineBadgeStatus.success,
            issueType: IssueType.ticketUsed,
            errorMessage: decoded['message'],
          ));
        }
      } else {
        emit(state.copyWith(
          status: IssueOnlineBadgeStatus.success,
          issueType: IssueType.failed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: IssueOnlineBadgeStatus.success,
          issueType: IssueType.failed,
          errorMessage: e.toString()));
    }
  }
}
