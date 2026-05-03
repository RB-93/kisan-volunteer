import 'package:equatable/equatable.dart';
import '../../../model/volunteer.dart';
import '../../../model/volunteer_list_response.dart';
import '../../../model/volunteer_log.dart';

enum VolunteerBadgeStatus { initial, loading, success, failure, error }

class VolunteerBadgeActionState extends Equatable {
  final VolunteerBadgeStatus status;
  final List<VolunteerLog> allottedLog;
  final List<VolunteerLog> collectedLog;
  final String errorMsg;
  final VolResponse? updatedVolunteer;

  const VolunteerBadgeActionState({
    this.status = VolunteerBadgeStatus.initial,
    this.allottedLog = const [],
    this.collectedLog = const [],
    this.errorMsg = '',
    this.updatedVolunteer,
  });

  VolunteerBadgeActionState copyWith({
    VolunteerBadgeStatus? status,
    List<VolunteerLog>? allottedLog,
    List<VolunteerLog>? collectedLog,
    String? errorMsg,
    VolResponse? updatedVolunteer,
  }) {
    return VolunteerBadgeActionState(
      status: status ?? this.status,
      allottedLog: allottedLog ?? this.allottedLog,
      collectedLog: collectedLog ?? this.collectedLog,
      errorMsg: errorMsg ?? this.errorMsg,
      updatedVolunteer: updatedVolunteer ?? this.updatedVolunteer,
    );
  }

  @override
  List<Object?> get props =>
      [status, allottedLog, collectedLog, errorMsg, updatedVolunteer];
}
