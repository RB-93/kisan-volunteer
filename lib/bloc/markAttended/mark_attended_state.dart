part of 'mark_attended_bloc.dart';

enum MarkAttendedStatus { init, loading, success, error }

class MarkAttendedState extends Equatable {
  final IssueType? issueType;
  final MarkAttendedStatus status;

  final String? errorMessage;

   const MarkAttendedState(
      {this.issueType,
      this.errorMessage,
      this.status = MarkAttendedStatus.init});

  MarkAttendedState copyWith({
    IssueType? issueType,
    MarkAttendedStatus? status,
    String? errorMessage,
  }) {
    return MarkAttendedState(
        issueType: issueType ?? this.issueType,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage);
  }

  @override
  List<Object?> get props => [issueType, status, errorMessage];
}
