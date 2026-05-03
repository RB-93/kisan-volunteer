import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../constant/enums.dart';
import '../../constant/constant.dart';
import '../../constant/enums.dart';
import '../../service/issue_badge/issue_badge_api_service.dart';

part 'exit_scan_event.dart';
part 'exit_scan_state.dart';

class ExitScanBloc extends Bloc<ExitScanEvent, ExitScanState> {
  IssueBadgeApiService apiService;

  ExitScanBloc({required this.apiService}) : super(ExitScanState()) {
    on<ExitScan>(_exitScan);
  }

  Future<FutureOr<void>> _exitScan(
      ExitScan event, Emitter<ExitScanState> emit) async {
    emit(ExitScanState(status: ExitScanStatus.loading));
    Map<String, dynamic> data = {
      "badge_code": event.badgeCode,
      "event_code": eventCode,
      "source": source
    };
    try {
      final response = await apiService.exitScan(data);

      if (response.statusCode == 200) {
        emit(state.copyWith(
          status: ExitScanStatus.success,
          badgeScanAction: BadgeScanAction.badgefound,
        ));
      } else if (response.statusCode == 400) {
        emit(state.copyWith(
          status: ExitScanStatus.success,
          badgeScanAction: BadgeScanAction.badgefailed,
          errorMessage: response.body['message'],
        ));
      } else {
        emit(state.copyWith(
          status: ExitScanStatus.success,
          badgeScanAction: BadgeScanAction.badgefailed,
          errorMessage: response.body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: ExitScanStatus.success,
          badgeScanAction: BadgeScanAction.badgefailed,
          errorMessage: e.toString()));
    }
  }
}
