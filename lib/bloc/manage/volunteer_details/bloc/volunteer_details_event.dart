part of 'volunteer_details_bloc.dart';

class VolunteerDetailsEvent extends Equatable {
  final String userId;
  final String logType;
  const VolunteerDetailsEvent(
    this.userId,
    this.logType,
  );

  @override
  List<Object> get props => [
        userId,
        logType,
      ];
}
