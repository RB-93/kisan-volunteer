import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';


import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../model/ticket_data.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'support_event.dart';
part 'support_state.dart';

class SupportBloc extends Bloc<SupportEvent, SupportState> {
  IssueBadgeApiService apiService;

  SupportBloc({required this.apiService}) : super(SupportState()) {
    on<GetSupport>(_getSupport);
  }

  Future<void> _getSupport(GetSupport event, Emitter<SupportState> emit) async {
    emit(SupportState(status: SupportStatus.loading));
    Map<String, dynamic> data = {
      "mobile": "+91${event.mobile}",
      "event_code": eventCode,
    };
    try {
      final response = await apiService.getSupport(data);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['response_code'] == 0) {
          final ticketList = (body['data']['tickets'] as List? ?? [])
              .map((e) => TicketData.fromSupportJson(e))
              .toList();

          final pendingList =
              (body['data']['pending_invitations'] as List? ?? [])
                  .map((e) => TicketData.fromSupportJson(e))
                  .toList();

          if (ticketList.isEmpty && pendingList.isEmpty) {
            emit(state.copyWith(
              status: SupportStatus.success,
              supportResponseType: SupportResponseType.empty,
              errorMessage: body['message'],
            ));
          } else {
            emit(state.copyWith(
              status: SupportStatus.success,
              supportResponseType: SupportResponseType.success,
              tickets: ticketList,
              pendingInvitations: pendingList,
              errorMessage: body['message'],
            ));
          }
        } else {
          emit(state.copyWith(
            status: SupportStatus.success,
            supportResponseType: SupportResponseType.empty,
            errorMessage: body['message'],
          ));
        }

        
      } else {
        emit(state.copyWith(
          status: SupportStatus.success,
          supportResponseType: SupportResponseType.failed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: SupportStatus.success,
          supportResponseType: SupportResponseType.failed,
          errorMessage: e.toString()));
    }
  }
}
