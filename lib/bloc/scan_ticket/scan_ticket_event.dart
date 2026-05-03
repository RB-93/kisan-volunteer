part of 'scan_ticket_bloc.dart';

abstract class ScanTicketEvent extends Equatable {
  const ScanTicketEvent();

  @override
  List<Object> get props => [];
}

class ScanTicket extends ScanTicketEvent {
  final String ticketCode;
  const ScanTicket({required this.ticketCode});

    @override
  List<Object> get props => [ticketCode];
}
