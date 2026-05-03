// class Volunteer {
//   final int id;
//   final String name;
//   final String mobile;

//   ///----- Issued Count
//   final int singleEntryIssuedCount;
//   final int multiEntryIssuedCount;
//   final int exhBadgeIssuedCount;

//   ///----- Allotted Count
//   final int singleEntryAllottedCount;
//   final int multiEntryAllottedCount;
//   final int exhBadgeAllottedCount;

//   ///----- Collected Count
//   final int singleEntryColledtedCount;
//   final int multiEntryColledtedCount;
//   final int exhBadgeColledtedCount;

//   ///------Balance
//   final int singleEntryBalance;
//   final int multiEntryBalance;
//   final int exhBadgeBalance;
//   final int totalBalance;

//   const Volunteer({
//     required this.id,
//     required this.name,
//     required this.mobile,
//     required this.singleEntryIssuedCount,
//     required this.multiEntryIssuedCount,
//     required this.exhBadgeIssuedCount,
//     required this.singleEntryAllottedCount,
//     required this.multiEntryAllottedCount,
//     required this.exhBadgeAllottedCount,
//     required this.singleEntryColledtedCount,
//     required this.multiEntryColledtedCount,
//     required this.exhBadgeColledtedCount,
//     required this.singleEntryBalance,
//     required this.multiEntryBalance,
//     required this.exhBadgeBalance,
//     required this.totalBalance,
//   });
// }

import 'volunteer_list_response.dart';

class Volunteer {
  final int id;
  final String name;
  final String mobile;

  ///----- Issued Count
  final int singleEntryIssuedCount;
  final int multiEntryIssuedCount;
  final int exhBadgeIssuedCount;

  ///----- Allotted Count
  final int singleEntryAllottedCount;
  final int multiEntryAllottedCount;
  final int exhBadgeAllottedCount;

  ///----- Collected Count
  final int singleEntryColledtedCount;
  final int multiEntryColledtedCount;
  final int exhBadgeColledtedCount;

  ///------ Balance
  final int singleEntryBalance;
  final int multiEntryBalance;
  final int exhBadgeBalance;
  final int totalBalance;

  const Volunteer({
    required this.id,
    required this.name,
    required this.mobile,
    required this.singleEntryIssuedCount,
    required this.multiEntryIssuedCount,
    required this.exhBadgeIssuedCount,
    required this.singleEntryAllottedCount,
    required this.multiEntryAllottedCount,
    required this.exhBadgeAllottedCount,
    required this.singleEntryColledtedCount,
    required this.multiEntryColledtedCount,
    required this.exhBadgeColledtedCount,
    required this.singleEntryBalance,
    required this.multiEntryBalance,
    required this.exhBadgeBalance,
    required this.totalBalance,
  });

  /// Factory constructor to convert VolResponse into Volunteer
  factory Volunteer.fromVolResponse(VolResponse response) {
    return Volunteer(
      id: response.userId ?? 0,
      name: response.volunteerName ?? 'Unknown',
      mobile: response.mobile1 ?? '',
      singleEntryIssuedCount: response.singleIssuedCount ?? 0,
      multiEntryIssuedCount: response.multiIssuedCount ?? 0,
      exhBadgeIssuedCount: response.exhibitorIssuedCount ?? 0,
      singleEntryAllottedCount: response.singleAllotedCount ?? 0,
      multiEntryAllottedCount: response.multiAllotedCount ?? 0,
      exhBadgeAllottedCount: response.exhibitorAllotedCount ?? 0,
      singleEntryColledtedCount: response.singleCollectedCount ?? 0,
      multiEntryColledtedCount: response.multiCollectedCount ?? 0,
      exhBadgeColledtedCount: response.exhibitorCollectedCount ?? 0,
      singleEntryBalance: response.singleBalanceCount ?? 0,
      multiEntryBalance: response.multiBalanceCount ?? 0,
      exhBadgeBalance: response.exhibitorBalanceCount ?? 0,
      totalBalance: response.totalBalanceCount ?? 0,
    );
  }
}
