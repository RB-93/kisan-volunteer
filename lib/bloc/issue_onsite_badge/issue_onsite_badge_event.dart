part of 'issue_onsite_badge_bloc.dart';

class IssueOnsiteBadgeEvent extends Equatable {
  final int? isChild;

  final String? registerTypeCode;
  final DataEntryObj? dataEntryObj;

  const IssueOnsiteBadgeEvent(this.isChild, this.registerTypeCode,this.dataEntryObj);

  @override
  List<Object> get props => [isChild!, registerTypeCode!, dataEntryObj!];
}
