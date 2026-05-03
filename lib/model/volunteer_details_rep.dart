
import 'volunteer_log_resp.dart';

class VolunteerDetailsResp {
  int? responseCode;
  String? message;
  String? success;
  Details? data;
  int? count;
  int? timeInMillis;

  VolunteerDetailsResp(
      {this.responseCode,
      this.message,
      this.success,
      this.data,
      this.count,
      this.timeInMillis});

  VolunteerDetailsResp.fromJson(Map<String, dynamic> json) {
    responseCode = json['response_code'];
    message = json['message'];
    success = json['success'];
    data = json['data'] != null ? new Details.fromJson(json['data']) : null;
    count = json['count'];
    timeInMillis = json['timeInMillis'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['response_code'] = this.responseCode;
    data['message'] = this.message;
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['count'] = this.count;
    data['timeInMillis'] = this.timeInMillis;
    return data;
  }
}

class Details {
  int? userId;
  String? mobile1;
  String? volunteerName;
  int? exhibitorAllotedCount;
  int? exhibitorCollectedCount;
  int? exhibitorIssuedCount;
  int? exhibitorBalanceCount;
  int? multiAllotedCount;
  int? multiCollectedCount;
  int? multiIssuedCount;
  int? multiBalanceCount;
  int? singleAllotedCount;
  int? singleCollectedCount;
  int? singleIssuedCount;
  int? singleBalanceCount;
  int? totalAllotedCount;
  int? totalCollectedCount;
  int? totalIssuedCount;
  int? totalBalanceCount;
  List<VolunteerLogResp>? log;

  Details(
      {this.userId,
      this.mobile1,
      this.volunteerName,
      this.exhibitorAllotedCount,
      this.exhibitorCollectedCount,
      this.exhibitorIssuedCount,
      this.exhibitorBalanceCount,
      this.multiAllotedCount,
      this.multiCollectedCount,
      this.multiIssuedCount,
      this.multiBalanceCount,
      this.singleAllotedCount,
      this.singleCollectedCount,
      this.singleIssuedCount,
      this.singleBalanceCount,
      this.totalAllotedCount,
      this.totalCollectedCount,
      this.totalIssuedCount,
      this.totalBalanceCount,
      this.log});

  Details.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    mobile1 = json['mobile1'];
    volunteerName = json['volunteer_name'];
    exhibitorAllotedCount = json['exhibitor_alloted_count'];
    exhibitorCollectedCount = json['exhibitor_collected_count'];
    exhibitorIssuedCount = json['exhibitor_issued_count'];
    exhibitorBalanceCount = json['exhibitor_balance_count'];
    multiAllotedCount = json['multi_alloted_count'];
    multiCollectedCount = json['multi_collected_count'];
    multiIssuedCount = json['multi_issued_count'];
    multiBalanceCount = json['multi_balance_count'];
    singleAllotedCount = json['single_alloted_count'];
    singleCollectedCount = json['single_collected_count'];
    singleIssuedCount = json['single_issued_count'];
    singleBalanceCount = json['single_balance_count'];
    totalAllotedCount = json['total_alloted_count'];
    totalCollectedCount = json['total_collected_count'];
    totalIssuedCount = json['total_issued_count'];
    totalBalanceCount = json['total_balance_count'];
    if (json['log'] != null) {
      log = <VolunteerLogResp>[];
      json['log'].forEach((v) {
        log!.add(VolunteerLogResp.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['mobile1'] = this.mobile1;
    data['volunteer_name'] = this.volunteerName;
    data['exhibitor_alloted_count'] = this.exhibitorAllotedCount;
    data['exhibitor_collected_count'] = this.exhibitorCollectedCount;
    data['exhibitor_issued_count'] = this.exhibitorIssuedCount;
    data['exhibitor_balance_count'] = this.exhibitorBalanceCount;
    data['multi_alloted_count'] = this.multiAllotedCount;
    data['multi_collected_count'] = this.multiCollectedCount;
    data['multi_issued_count'] = this.multiIssuedCount;
    data['multi_balance_count'] = this.multiBalanceCount;
    data['single_alloted_count'] = this.singleAllotedCount;
    data['single_collected_count'] = this.singleCollectedCount;
    data['single_issued_count'] = this.singleIssuedCount;
    data['single_balance_count'] = this.singleBalanceCount;
    data['total_alloted_count'] = this.totalAllotedCount;
    data['total_collected_count'] = this.totalCollectedCount;
    data['total_issued_count'] = this.totalIssuedCount;
    data['total_balance_count'] = this.totalBalanceCount;
    if (this.log != null) {
      data['log'] = this.log!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
