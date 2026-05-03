import '../constant/helper/state_city.dart';
import 'visit_log.dart';

class TicketData {
  TicketData({
    required this.ticketCode,
    required this.name,
    required this.state,
    required this.district,
    required this.mobile,
    required this.ticketTypeCode,
    this.badge,
    this.email,
    this.image,
    this.organization,
    this.badgeIssueDate,
    this.ticketIssueDate,
    this.volunteerId,
    this.attended,
    this.isEntryExpired,
    this.occupation,
    this.userId,
    this.is_child,
    this.isQrLocked,
    this.badgeCode,
    required this.welcomeUpgradeTicketTypeIds,
    required this.upgradeTicketTypes,
    this.invitedByOrganisationName,
    this.designation,
  });

  final int? ticketCode;
  final String name;
  final String? badge;
  final String state;
  final String district;
  final String? image;
  final String mobile;
  final String? email;
  final String? organization;
  final bool? isEntryExpired;
  final String? occupation;
  final DateTime? badgeIssueDate;
  final DateTime? ticketIssueDate;
  final int? volunteerId;
  final List<VisitLog>? attended;
  final String? badgeCode;
  final String ticketTypeCode;

  final int? userId;
  final bool? is_child;
  final bool? isQrLocked;
  final String welcomeUpgradeTicketTypeIds;
  final List<UpgradeTicketType> upgradeTicketTypes;
  final String? invitedByOrganisationName;
  final String? designation;

  factory TicketData.fromJson(Map<String, dynamic> json) {
    String? image;
    final body = json;

    final tcode = body['data']['ticket_details']['ticket_code'];

    final name = (body['data']['ticket_details']['first_name'] ?? '') +
        ' ' +
        (body['data']['ticket_details']['last_name'] ?? '');
    final badge = body['data']['ticket_details']['badge_code'];
    final state = body['data']['ticket_details']['state'] ?? statesList.first;
    final district =
        body['data']['ticket_details']['city'] ?? distList.first.first;

    if (body['data']['ticket_details']['image_url'] != '') {
      image = body['data']['ticket_details']['image_url'];
    }

    final mobile = body['data']['ticket_details']['mobile'];
    final isEntryExpired =
        body['data']['ticket_details']['is_entry_expired'] ?? false;
    //final isEntryExpired = true;

    final ticketType = body['data']['ticket_details']['ticket_type_code'];

    final occu = body['data']['ticket_details']['occupation'];

    final badgeIssueDateString =
        body['data']['ticket_details']['badge_created_datetime'];

    final uid = body['data']['ticket_details']['user_id'];
    final isQrLocked = body['data']['ticket_details']['is_qr_locked'];
    final isChild = body['data']['ticket_details']['is_child'];

    DateTime? badgeIssueDatetime;

    if (badgeIssueDateString != null) {
      badgeIssueDatetime = DateTime.tryParse(badgeIssueDateString)?.toLocal();
    }

    final ticketIssueDateString =
        body['data']['ticket_details']['created_datetime'];

    DateTime? ticketIssueDatetime;

    if (ticketIssueDateString != null) {
      ticketIssueDatetime = DateTime.tryParse(ticketIssueDateString)?.toLocal();
    }

    final volId = body['data']['ticket_details']['badge_created_volunteer_id'];
    final invitedByOrganisationName =
        body['data']['ticket_details']['invited_by_organisation_name'];
    final designation = body['data']['ticket_details']['designation'];

    final email = body['data']['ticket_details']['email'];
    final organization = body['data']['ticket_details']['company_name'];
    final badgeCode = body['data']['ticket_details']['badge_code'];

    List<VisitLog>? attended;
    if (body['data']['attended'] != null &&
        (body['data']['attended'] as List).isNotEmpty) {
      attended = [];

      for (final i in (body['data']['attended'] as List)) {
        attended.add(VisitLog.fromJson(i));
      }
      attended.removeLast();
    }

    final welcomeUpgradeTicketTypeIds =
        body['data']['ticket_details']['welcome_upgrade_ticket_type_ids'] ?? "";
    final upgradeTicketTypes = (body['data']['ticket_details']
                ['upgrade_ticket_types'] as List<dynamic>? ??
            [])
        .map((e) => UpgradeTicketType.fromJson(e))
        .toList();

    return TicketData(
      ticketCode: tcode,
      name: name,
      state: state,
      district: district,
      mobile: mobile,
      attended: attended,
      badge: badge,
      volunteerId: volId,
      badgeIssueDate: badgeIssueDatetime,
      ticketIssueDate: ticketIssueDatetime,
      image: image,
      email: email,
      isEntryExpired: isEntryExpired,
      organization: organization,
      ticketTypeCode: ticketType,
      occupation: occu,
      userId: uid,
      is_child: isChild,
      isQrLocked: isQrLocked,
      welcomeUpgradeTicketTypeIds: welcomeUpgradeTicketTypeIds,
      upgradeTicketTypes: upgradeTicketTypes,
      badgeCode: badgeCode,
      invitedByOrganisationName: invitedByOrganisationName,
      designation: designation,
    );
  }

  bool get isExhibitor {
    if (ticketTypeCode.contains('exhibitor')) {
      return true;
    }

    return false;
  }

  /// KISAN Multi Entry
  bool get isMultiEntry {
    if (ticketTypeCode.contains('multi_entry')) {
      return true;
    } else {
      return false;
    }
  }

  bool get isSingleEntry {
    if (ticketTypeCode == 'single_entry') {
      return true;
    } else {
      return false;
    }
  }

  bool get isOnsiteSingleEntry {
    if (ticketTypeCode == 'onsite_single_entry') {
      return true;
    } else {
      return false;
    }
  }

  bool get isOnsiteMultiEntry {
    if (ticketTypeCode == 'onsite_multi_entry') {
      return true;
    } else {
      return false;
    }
  }

  bool get isOnsiteBizPass {
    if (ticketTypeCode == 'onsite_biz_pass') {
      return true;
    } else {
      return false;
    }
  }

  bool get isChildEntry {
    if (ticketTypeCode.contains('child_single_entry')) {
      return true;
    } else {
      return false;
    }
  }

  bool get isOnsiteChildEntry {
    if (ticketTypeCode.contains('onsite_child_single_entry')) {
      return true;
    } else {
      return false;
    }
  }

  bool get is1stDayPass {
    if (ticketTypeCode.contains('first_day_single_entry')) {
      return true;
    } else {
      return false;
    }
  }

  bool get isBizPass {
    if (ticketTypeCode.contains('biz_pass')) {
      return true;
    } else {
      return false;
    }
  }

//Kisan Biz Badge
  bool get isVisitor {
    if (ticketTypeCode.contains('exhibition_entry')) {
      return true;
    } else {
      return false;
    }
  }

  bool get stdInviteByExibitor {
    if (ticketTypeCode.contains('standard_invite_by_exh')) {
      return true;
    } else {
      return false;
    }
  }

  bool get isOnsite {
    if (ticketTypeCode.contains('onsite')) {
      return true;
    } else {
      return false;
    }
  }

  bool get dataEntryDone {
    if (name.trim().isEmpty) {
      return false;
    }
    return true;
  }

  factory TicketData.fromSupportJson(Map<String, dynamic> json) {
    String? image;
    final body = json;

    final tcode = body['ticket_code'];

    final name = (body['first_name'] ?? '-') + ' ' + (body['last_name'] ?? '-');
    final badge = body['badge_code'];
    final state = body['state'] ?? statesList.first;
    final district = body['city'] ?? distList.first.first;
    final isEntryExpired = body['is_entry_expired'] ?? false;

    if (body['image_url'] != '') {
      image = body['image_url'];
    }

    final mobile = body['mobile'];
    final ticketType = body['ticket_type_code'];
    final uid = body['user_id'];
    final isChild = body['is_child'];

    final badgeIssueDateString = body['badge_created_datetime'];

    DateTime? badgeIssueDatetime;

    if (badgeIssueDateString != null) {
      badgeIssueDatetime = DateTime.tryParse(badgeIssueDateString)?.toLocal();
    }

    final ticketIssueDateString = body['created_datetime'];

    DateTime? ticketIssueDatetime;

    if (ticketIssueDateString != null) {
      ticketIssueDatetime = DateTime.tryParse(ticketIssueDateString)?.toLocal();
    }

    final volId = body['badge_created_volunteer_id'];
    final isQrLocked = body['is_qr_locked'];
    final email = body['email'];
    final occu = body['occupation'];
    final organization = body['company_name'];

    return TicketData(
      ticketCode: tcode,
      name: name,
      isEntryExpired: isEntryExpired,
      state: state,
      district: district,
      mobile: mobile,
      attended: null,
      badge: badge,
      volunteerId: volId,
      badgeIssueDate: badgeIssueDatetime,
      ticketIssueDate: ticketIssueDatetime,
      image: image,
      email: email,
      organization: organization,
      ticketTypeCode: ticketType,
      occupation: occu,
      userId: uid,
      is_child: isChild,
      isQrLocked: isQrLocked,
      welcomeUpgradeTicketTypeIds: "",
      upgradeTicketTypes: [],
      invitedByOrganisationName: "",
      designation: "",
    );
  }
}

// Upgrade ticket types model
class UpgradeTicketType {
  final int id;
  final String code;
  final String name;
  final String? appDisplayName;
  final String ticketIconUrl;

  UpgradeTicketType({
    required this.id,
    required this.code,
    required this.name,
    required this.appDisplayName,
    required this.ticketIconUrl,
  });

  factory UpgradeTicketType.fromJson(Map<String, dynamic> json) {
    return UpgradeTicketType(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      appDisplayName: json['app_display_name'],
      ticketIconUrl: json['ticket_icon_url'],
    );
  }
}
