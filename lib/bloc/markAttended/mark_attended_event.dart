part of 'mark_attended_bloc.dart';

abstract class MarkAttendedEvent extends Equatable {
  const MarkAttendedEvent();

  @override
  List<Object> get props => [];
}

class MarkAttended extends MarkAttendedEvent {
  final String badgeCode;
  const MarkAttended({required this.badgeCode});

  @override
  List<Object> get props => [badgeCode];
}
