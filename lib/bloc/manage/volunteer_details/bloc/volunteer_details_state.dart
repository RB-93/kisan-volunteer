part of 'volunteer_details_bloc.dart';

enum VolunteerDetailStatus { initial, loading, success, error }

class VolunteerDetailsState extends Equatable {
  final VolunteerDetailStatus status;
  final String errorMsg;
  final VolunteerDetailsResp? response;

  VolunteerDetailsState({
    this.status = VolunteerDetailStatus.initial,
    this.errorMsg = '',
    this.response,
  });

  VolunteerDetailsState copyWith({
    VolunteerDetailStatus? status,
    String? errorMsg,
    VolunteerDetailsResp? response,
  }) {
    return VolunteerDetailsState(
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
      response: response ?? this.response,
    );
  }

  @override
  List<Object?> get props => [status, errorMsg, response];
}
