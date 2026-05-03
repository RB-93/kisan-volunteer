import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/enums.dart';
import '../../model/ticket_data.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../model/ticket_data.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'scan_ticket_event.dart';
part 'scan_ticket_state.dart';

class ScanTicketBloc extends Bloc<ScanTicketEvent, ScanTicketState> {
  IssueBadgeApiService apiService;
  TicketData? scannedTicket;
  ScanTicketBloc({required this.apiService}) : super(const ScanTicketState()) {
    on<ScanTicket>(_scanTicket);
  }

  Future<FutureOr<void>> _scanTicket(
      ScanTicket event, Emitter<ScanTicketState> emit) async {
    emit(ScanTicketState(status: ScanTicketStatus.loading));
    Map<String, dynamic> data = {
      "ticket_code": event.ticketCode,
      "event_code": eventCode,
    };
    try {
      final response = await apiService.scanTicket(data);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        scannedTicket = TicketData.fromJson(jsonResponse);
        emit(state.copyWith(
            status: ScanTicketStatus.success,
            badgeScanAction: BadgeScanAction.ticketFound,
            ticket: scannedTicket));
      } else if (response.statusCode == 400) {
        final responseBody = jsonDecode(response.body);

        if (responseBody['response_code'] == 5001) {
          // Badge Code Already Used
          emit(state.copyWith(
            status: ScanTicketStatus.success,
            badgeScanAction: BadgeScanAction.badgeAlreadyIsued,
            errorMessage: responseBody['message'],
          ));
        } else {
          emit(state.copyWith(
            status: ScanTicketStatus.success,
            badgeScanAction: BadgeScanAction.ticketNotFound,
            errorMessage: response.body['message'],
          ));
        }
      } else {
        emit(state.copyWith(
          status: ScanTicketStatus.success,
          badgeScanAction: BadgeScanAction.ticketFailed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: ScanTicketStatus.success,
          badgeScanAction: BadgeScanAction.ticketFailed,
          errorMessage: e.toString()));
    }
  }
}
