part of 'scan_badge_bloc.dart';

abstract class ScanBadgeEvent extends Equatable {
  const ScanBadgeEvent();

  @override
  List<Object> get props => [];
}

class ScanBadge extends ScanBadgeEvent {
  final String badgeCode;
  final String actionfor;
  const ScanBadge({required this.badgeCode, required this.actionfor});

    @override
  List<Object> get props => [badgeCode, actionfor];
}
