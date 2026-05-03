import 'dart:convert'; // 👈 add this
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welcome_flutter/constant/Environment.dart';
import 'package:welcome_flutter/service/issue_badge/issue_badge_api_service.dart';

import '../../constant/constant.dart' show eventCode, source;
import '../../constant/enums.dart';
import '../../model/ticket_data.dart' show TicketData;

part 'upgrade_ticket_event.dart';
part 'upgrade_ticket_state.dart';

class UpgradeTicketBloc extends Bloc<UpgradeTicketEvent, UpgradeTicketState> {
  final IssueBadgeApiService apiService;
  TicketData? scannedBadge;

  UpgradeTicketBloc({required this.apiService}) : super(UpgradeTicketState()) {
    on<UpgradeTicketEvent>(_upgaradeTicket);
  }

  Future<void> _upgaradeTicket(
    UpgradeTicketEvent event,
    Emitter<UpgradeTicketState> emit,
  ) async {
    emit(state.copyWith(status: UpgradeTicketStatus.loading));

    final Map<String, dynamic> request = {
      "client_id": Environment.clientId,
      "new_badge_code": event.new_badge_code,
      "old_badge_code": event.old_badge_code,
      "event_code": eventCode,
      "register_type_code": event.ticketTypeCode,
      "source": source,
    };

    try {
      final response = await apiService.upgradeTicket(request);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        scannedBadge = TicketData.fromJson(jsonResponse);
        emit(state.copyWith(
            status: UpgradeTicketStatus.success,
            badgeScanAction: BadgeScanAction.badgefound,
            issueType: IssueType.upgradeBadgeIssue,
            ticket: scannedBadge));
      } else if (response.statusCode == 400) {
        final body = jsonDecode(response.body);
        if (body['response_code'] == 5002) {
          emit(state.copyWith(
            status: UpgradeTicketStatus.success,
            badgeScanAction: BadgeScanAction.badgenotfound,
            issueType: IssueType.failed,
            error: body['message'],
          ));
        } else if (body['response_code'] == 5003) {
          emit(state.copyWith(
            status: UpgradeTicketStatus.success,
            badgeScanAction: BadgeScanAction.badgeAlreadyIsued,
            issueType: IssueType.badgeAlreadyIsued,
            error: body['message'],
          ));
        }
      } else {
        final body = jsonDecode(response.body);
        emit(state.copyWith(
          status: UpgradeTicketStatus.success,
          issueType: IssueType.failed,
          badgeScanAction: BadgeScanAction.badgefailed,
          error: body['message'],
        ));
      }
    } catch (e) {
      emit(state.copyWith(
          status: UpgradeTicketStatus.success,
          issueType: IssueType.failed,
          badgeScanAction: BadgeScanAction.badgefailed,
          error: e.toString()));
    }
  }
}
