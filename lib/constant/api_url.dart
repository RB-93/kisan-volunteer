import 'Environment.dart';

class ApiUrl {
  static var baseUrl = Environment.apiHost;
  static var loginApi = '$baseUrl/volunteer/login/';
  static var eventDetails = '$baseUrl/visitor/get_event_info/';
  static var profileDetails = '$baseUrl/get_profile_details/';
  static var issueOnsiteBadge = '$baseUrl/volunteer/issue/onsite_v1/';
  static var getVolunteerListUrl = '$baseUrl/volunteer/get_volunteer_list/';
  static var volunteerBadgeLog = '$baseUrl/volunteer/add_volunteer_badge_log/';
  static var getVolunteerDetailsUrl =
      '$baseUrl/volunteer/get_volunteer_details/';
  static var scanTicket = '$baseUrl/volunteer/scan/ticket/';
  static var scanBadge = '$baseUrl/volunteer/scan/badge/';
  static var issueOnlineBadge = '$baseUrl/volunteer/issue/online_v1/';
  static var markAttended = '$baseUrl/volunteer/mark/attended';
  static var exitScan = '$baseUrl/volunteer/mark/exit';
  static var disconnect = '$baseUrl/volunteer/mark/disconnect';
  static var getSupport = '$baseUrl/volunteer/search/tickets';
  static var upgradeTicket = '$baseUrl/volunteer/upgrade/badge/';
}
