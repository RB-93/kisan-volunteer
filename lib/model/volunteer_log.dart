
import '../bloc/manage/badge_log/volunteer_badge_action_bloc.dart';
import 'package:intl/intl.dart';

class VolunteerLog {
  final String adminName;
  final int count;
  final BadgeType badgeType;
  final BadgeAction badgeAction;
  final DateTime logTime;

  VolunteerLog({
    required this.adminName,
    required this.count,
    required this.badgeType,
    required this.badgeAction,
    required this.logTime,
  });

  String get makeSentence {
    return '$adminName $actionString $count $badgeTypeString';
  }

  String get timeString {
    // return DateFormat.yMEd().add_jms().format(logTime);
    return DateFormat('EEE, d MMM |').add_jm().format(logTime);
  }

  String get actionString {
    switch (badgeAction) {
      case BadgeAction.allot:
        return 'allotted';
      case BadgeAction.collect:
        return 'collected';
      case BadgeAction.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  String get badgeTypeString {
    switch (badgeType) {
      case BadgeType.single:
        return 'single entry badges';
      case BadgeType.multi:
        return 'multi entry badges';
      case BadgeType.exhibition:
        return 'exhibitor badges';
      case BadgeType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}
