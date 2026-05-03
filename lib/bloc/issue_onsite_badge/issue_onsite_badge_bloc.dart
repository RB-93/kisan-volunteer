import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/Environment.dart';
import '../../constant/enums.dart';
import '../../constant/constant.dart';
import '../../model/data_entry_obj.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';
import '../onsite_data_entry/data_entry_bloc.dart';
part 'issue_onsite_badge_event.dart';
part 'issue_onsite_badge_state.dart';

class IssueOnsiteBadgeBloc
    extends Bloc<IssueOnsiteBadgeEvent, IssueOnsiteBadgeState> {
  // DataEntryBloc dataEntryBloc;
  IssueBadgeApiService apiService;

  IssueOnsiteBadgeBloc({required this.apiService})
      : super(IssueOnsiteBadgeState()) {
    on<IssueOnsiteBadgeEvent>(_onsiteIssueBadge);
  }

  Future<FutureOr<void>> _onsiteIssueBadge(
      IssueOnsiteBadgeEvent event, Emitter<IssueOnsiteBadgeState> emit) async {
    emit(IssueOnsiteBadgeState(status: OnsiteBadgeStatus.loading));
    final obj = event.dataEntryObj;
    Map<String, dynamic> data = {
      "client_id": Environment.clientId,
      "badge_code": obj?.badge,
      "form_code": obj?.badge,
      "mobile": obj?.mobile,
      "first_name": obj?.firstName,
      "last_name": obj?.lastName,
      "state": obj?.state,
      "city": obj?.district,
      "email": obj?.email,
      "organisation": obj?.organisation,
      "designation": obj?.designation,
      "occupation": obj?.occupation,
      "interest": obj?.interest,
      "answer_que": obj?.answerQue,
      "is_child": event.isChild,
      "event_code": eventCode,
      "source": source,
      "register_type_code": event.registerTypeCode,
      "image_url": obj?.imageUrl,
    };
    final response = await apiService.onsiteIssueBadge(data).onError(
        (error, stackTrace) => emit(IssueOnsiteBadgeState(
            status: OnsiteBadgeStatus.error, errorMsg: error.toString())));
    try {
      if (response["success"] == "true") {
        if (response['response_code'] == 0) {
          emit(state.copyWith(
            issueType: IssueType.issued,
            status: OnsiteBadgeStatus.success,
            errorMsg: "",
            isSuccess: true,
          ));
        }

        if (response['response_code'] == 5002 ||
            response['response_code'] == 5003) {
          emit(state.copyWith(
            issueType: IssueType.badgeAlreadyIsued,
            status: OnsiteBadgeStatus.error,
            errorMsg: "",
            isSuccess: true,
          ));
        } else {
          if (response!['response_code'] == 2065) {
            emit(state.copyWith(
              issueType: IssueType.notTicketNumber,
              status: OnsiteBadgeStatus.error,
              errorMsg: "",
              isSuccess: true,
            ));
          }
        }
      } else {
        //if (response?.statusCode == 400) {
        if (response!['response_code'] == 5002 ||
            response!['response_code'] == 5003) {
          emit((state).copyWith(
              status: OnsiteBadgeStatus.error,
              issueType: IssueType.badgeAlreadyIsued,
              errorMsg: "something went wrong",
              isSuccess: false,
              error: "something went wrong"));
        } else {
          if (response!['response_code'] == 2065) {
            emit((state).copyWith(
              status: OnsiteBadgeStatus.error,
              issueType: IssueType.notTicketNumber,
              errorMsg: "something went wrong",
              error: "something went wrong",
              isSuccess: false,
            ));
          }
        }
      }
    } catch (e) {
      emit((state).copyWith(
        status: OnsiteBadgeStatus.error,
        issueType: IssueType.notTicketNumber,
        errorMsg: "something went wrong",
        isSuccess: false,
      ));
    }
  }
}
