import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../model/ticket_data.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'scan_badge_event.dart';
part 'scan_badge_state.dart';

class ScanBadgeBloc extends Bloc<ScanBadgeEvent, ScanBadgeState> {
  IssueBadgeApiService apiService;
  TicketData? scannedBadge;
  ScanBadgeBloc({required this.apiService}) : super(ScanBadgeState()) {
    on<ScanBadge>(_scanBadge);
  }

  Future<FutureOr<void>> _scanBadge(
      ScanBadge event, Emitter<ScanBadgeState> emit) async {
    emit(ScanBadgeState(status: ScanBadgeStatus.loading));
    Map<String, dynamic> data = {
      "badge_code": event.badgeCode,
      "event_code": eventCode,
      "for": event.actionfor
    };
    try {
      final response = await apiService.scanBadge(data);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        scannedBadge = TicketData.fromJson(jsonResponse);
        emit(state.copyWith(
            status: ScanBadgeStatus.success,
            badgeScanAction: BadgeScanAction.badgefound,
            scannedBadge: scannedBadge));
      } else if (response.statusCode == 400) {
        if (response.body['response_code'] == 5002) {
          emit(state.copyWith(
            status: ScanBadgeStatus.success,
            badgeScanAction: BadgeScanAction.badgenotfound,
            errorMessage: response.body['message'],
          ));
        }
      } else {
        emit(state.copyWith(
          status: ScanBadgeStatus.success,
          badgeScanAction: BadgeScanAction.badgefailed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: ScanBadgeStatus.success,
          badgeScanAction: BadgeScanAction.badgefailed,
          errorMessage: e.toString()));
    }
  }
}
