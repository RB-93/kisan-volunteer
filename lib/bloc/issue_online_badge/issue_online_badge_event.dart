part of 'issue_online_badge_bloc.dart';

abstract class IssueOnlineBadgeEvent extends Equatable {
  const IssueOnlineBadgeEvent();

  @override
  List<Object?> get props => [];
}

class IssueOnlineBadge extends IssueOnlineBadgeEvent {
  final String ticketCode;
  final String badgeCode;
  final String? imageUrl;

  const IssueOnlineBadge({required this.ticketCode,required this.badgeCode,this.imageUrl});

    @override
  List<Object?> get props => [ticketCode, badgeCode,imageUrl!];
}
