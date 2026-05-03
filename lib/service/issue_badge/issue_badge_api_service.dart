abstract class IssueBadgeApiService {
  Future<dynamic> onsiteIssueBadge(dynamic data);
  Future<dynamic> scanTicket(dynamic data);
  Future<dynamic> onlineIssueBadge(dynamic data);
  Future<dynamic> markAttended(dynamic data);
  Future<dynamic> scanBadge(dynamic data);
  Future<dynamic> exitScan(dynamic data);
  Future<dynamic> disconnect(dynamic data);
  Future<dynamic> getSupport(dynamic data);
  Future<dynamic> upgradeTicket(dynamic data);
}
