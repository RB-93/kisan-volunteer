part of 'upgrade_ticket_bloc.dart';

 class UpgradeTicketEvent extends Equatable {
  final String old_badge_code;
  final String ticketTypeCode;
  final String new_badge_code;
  const UpgradeTicketEvent({this.old_badge_code = '', this.ticketTypeCode = '', required this.new_badge_code});

  @override
  List<Object> get props => [old_badge_code, ticketTypeCode, new_badge_code];
}
