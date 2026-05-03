part of 'upgrade_ticket_bloc.dart';

enum UpgradeTicketStatus { init, loading, success, error, badgeAlreadyIsued }

class UpgradeTicketState extends Equatable {
  final UpgradeTicketStatus status;
  final BadgeScanAction? badgeScanAction;
  final TicketData? ticket;
  final String error;
  final bool isSuccess;
  final IssueType issueType;
  final String errorMsg;

  const UpgradeTicketState({
    this.status = UpgradeTicketStatus.init,
    this.badgeScanAction,
    this.ticket,
    this.error = '',
    this.isSuccess = false,
    this.issueType = IssueType.none,
    this.errorMsg = '',
  });

  UpgradeTicketState copyWith({
    UpgradeTicketStatus? status,
    BadgeScanAction? badgeScanAction,
    TicketData? ticket,
    String? error,
    bool? isSuccess,
    IssueType? issueType,
    String? errorMsg,
  }) {
    return UpgradeTicketState(
        status: status ?? this.status,
        badgeScanAction: badgeScanAction ?? this.badgeScanAction,
        ticket: ticket ?? this.ticket,
        error: error ?? this.error,
        isSuccess: isSuccess ?? this.isSuccess,
        issueType: issueType ?? this.issueType,
        errorMsg: errorMsg ?? this.errorMsg);
  }

  @override
  List<Object?> get props =>
      [status, badgeScanAction, ticket, error, isSuccess, issueType, errorMsg];
}
