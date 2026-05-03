part of 'volunteer_badge_action_bloc.dart';


class VolunteerBadgeActionEvent extends Equatable {
  final int userId;
  final BadgeAction badgeAction;
  final BadgeType badgeType;
  final int count;

  const VolunteerBadgeActionEvent({
    this.userId = 0,
    this.badgeAction = BadgeAction.none,
    this.badgeType = BadgeType.none,
    this.count = 0,
  });

  @override
  List<Object> get props => [userId, badgeAction, badgeType, count];
}
