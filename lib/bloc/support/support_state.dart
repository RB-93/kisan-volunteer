part of 'support_bloc.dart';

enum SupportStatus { init, loading, success, error }

class SupportState extends Equatable {
  final SupportResponseType? supportResponseType;
  final SupportStatus status;
  final List<TicketData>? tickets;
  final List<TicketData>? pendingInvitations;
  final String? mobileNumber;
  final String? errorMessage;

  const SupportState(
      {this.supportResponseType,
      this.status = SupportStatus.init,
      this.tickets,
      this.pendingInvitations,
      this.mobileNumber,
      this.errorMessage});

      SupportState copyWith({
         SupportResponseType? supportResponseType,
   SupportStatus? status,
   List<TicketData>? tickets,
   List<TicketData>? pendingInvitations,
   String? mobileNumber,
   String? errorMessage,
      }){return SupportState(
        supportResponseType: supportResponseType ?? this.supportResponseType,
        status: status ?? this.status,
        tickets: tickets ?? this.tickets,
        pendingInvitations: pendingInvitations ?? this.pendingInvitations,
        mobileNumber: mobileNumber ?? this.mobileNumber,
        errorMessage: errorMessage ?? this.errorMessage,
        
      );}

  @override
  List<Object?> get props =>
      [supportResponseType, status, tickets, pendingInvitations,mobileNumber, errorMessage];
}
