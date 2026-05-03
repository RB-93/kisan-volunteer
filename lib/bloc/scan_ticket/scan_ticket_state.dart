part of 'scan_ticket_bloc.dart';

enum ScanTicketStatus { init, loading, success, error }

class ScanTicketState extends Equatable {
  final BadgeScanAction? badgeScanAction;
  final ScanTicketStatus status;
  final TicketData? ticket;
  final String? errorMessage;

  const ScanTicketState(
      {this.badgeScanAction,
      this.ticket,
      this.errorMessage,
      this.status = ScanTicketStatus.init});

  ScanTicketState copyWith({
    BadgeScanAction? badgeScanAction,
    ScanTicketStatus? status,
    TicketData? ticket,
    String? errorMessage,
  }) {
    return ScanTicketState(
        badgeScanAction: badgeScanAction ?? this.badgeScanAction,
        status: status ?? this.status,
        ticket: ticket ?? this.ticket,
        errorMessage: errorMessage ?? this.errorMessage);
  }

  @override
  List<Object?> get props => [badgeScanAction, status, ticket, errorMessage];
}
