part of 'issue_online_badge_bloc.dart';

enum IssueOnlineBadgeStatus { init, loading, success, error }

class IssueOnlineBadgeState extends Equatable {
  final IssueType? issueType;
  final IssueOnlineBadgeStatus status;
  final String? errorMessage;

  const IssueOnlineBadgeState(
      {this.issueType,
      this.errorMessage,
      this.status = IssueOnlineBadgeStatus.init});

  IssueOnlineBadgeState copyWith({
    IssueType? issueType,
    IssueOnlineBadgeStatus? status,
    String? errorMessage,
  }) {
    return IssueOnlineBadgeState(
        issueType: issueType ?? this.issueType,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage);
  }

  @override
  List<Object?> get props => [issueType, status, errorMessage];
}
