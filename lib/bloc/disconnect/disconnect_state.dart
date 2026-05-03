part of 'disconnect_bloc.dart';

enum DisconnectStatus { init, loading, success, error }

class DisconnectState extends Equatable {
  final IssueType? issueType;
  final DisconnectStatus status;

  final String? errorMessage;

  const DisconnectState(
      {this.issueType, this.errorMessage, this.status = DisconnectStatus.init});

  DisconnectState copyWith({
    IssueType? issueType,
    DisconnectStatus? status,
    String? errorMessage,
  }) {
    return DisconnectState(
        issueType: issueType ?? this.issueType,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage);
  }

  @override
  List<Object?> get props => [issueType, status, errorMessage];
}
