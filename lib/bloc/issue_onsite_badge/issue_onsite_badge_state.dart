part of 'issue_onsite_badge_bloc.dart';

enum OnsiteBadgeStatus {
  init,
  loading,
  success,
  error,
  notTicketNumber,
  badgeAlreadyIsued
}

class IssueOnsiteBadgeState extends Equatable {
  final OnsiteBadgeStatus status;
  final String error;
  final bool isSuccess;
  final IssueType issueType;
  final String errorMsg;
  const IssueOnsiteBadgeState(
      {this.status = OnsiteBadgeStatus.init,
      this.error = '',
      this.isSuccess = false,
      this.issueType = IssueType.none,
      this.errorMsg = ''});

  IssueOnsiteBadgeState copyWith({
    OnsiteBadgeStatus? status,
    String? error,
    bool? isSuccess,
    IssueType? issueType,
    String? errorMsg,
  }) {
    return IssueOnsiteBadgeState(
        status: status ?? this.status,
        error: error ?? this.error,
        isSuccess: isSuccess ?? this.isSuccess,
        issueType: issueType ?? this.issueType,
        errorMsg: errorMsg ?? this.errorMsg);
  }

  @override
  List<Object> get props => [status, error, isSuccess, issueType, errorMsg];
}
