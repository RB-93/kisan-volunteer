
import 'package:equatable/equatable.dart';
import '../../../model/volunteer_list_response.dart';
import '../../../model/volunteer.dart';

enum VolunteerListStatus { initial, loading, success, error }

class GetVolunteerListState extends Equatable {
  final VolunteerListStatus status;
  final VolunterListResponse? response;
  final List<Volunteer> volunteerList;
  final String errorMsg;

  const GetVolunteerListState({
    this.status = VolunteerListStatus.initial,
    this.response,
    this.volunteerList = const [],
    this.errorMsg = '',
  });

  GetVolunteerListState copyWith({
    VolunteerListStatus? status,
    VolunterListResponse? response,
    List<Volunteer>? volunteerList,
    String? errorMsg,
  }) {
    return GetVolunteerListState(
      status: status ?? this.status,
      response: response ?? this.response,
      volunteerList: volunteerList ?? this.volunteerList,
      errorMsg: errorMsg ?? this.errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, response, volunteerList, errorMsg];
}
