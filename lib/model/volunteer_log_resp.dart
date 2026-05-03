class VolunteerLogResp {
  String? id;
  int? toUserid;
  int? createdByUserid;
  String? type;
  String? createdDatetime;
  String? badgeType;
  int? count;
  String? createdByFirstName;
  String? createdByLastName;

  VolunteerLogResp(
      {this.id,
      this.toUserid,
      this.createdByUserid,
      this.type,
      this.createdDatetime,
      this.badgeType,
      this.count,
      this.createdByFirstName,
      this.createdByLastName});

  VolunteerLogResp.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    toUserid = json['to_userid'];
    createdByUserid = json['created_by_userid'];
    type = json['type'];
    createdDatetime = json['created_datetime'];
    badgeType = json['badge_type'];
    count = json['count'];
    createdByFirstName = json['created_by_first_name'];
    createdByLastName = json['created_by_last_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['to_userid'] = this.toUserid;
    data['created_by_userid'] = this.createdByUserid;
    data['type'] = this.type;
    data['created_datetime'] = this.createdDatetime;
    data['badge_type'] = this.badgeType;
    data['count'] = this.count;
    data['created_by_first_name'] = this.createdByFirstName;
    data['created_by_last_name'] = this.createdByLastName;
    return data;
  }
}
