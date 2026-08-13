class TeamListModel {
  final bool? success;
  final List<TeamListData>? teamMembers;
  final int? count;
  final TeamStatistics? statistics;

  // Alias for backward compatibility
  List<TeamListData>? get data => teamMembers;

  TeamListModel({this.success, this.teamMembers, this.count, this.statistics});

  factory TeamListModel.fromJson(Map<String, dynamic> json) => TeamListModel(
        success: json["success"],
        teamMembers: json["teamMembers"] == null
            ? []
            : List<TeamListData>.from(
                json["teamMembers"]!.map((x) => TeamListData.fromJson(x)),
              ),
        count: json["count"],
        statistics: json['statistics'] != null
            ? TeamStatistics.fromJson(json['statistics'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "teamMembers": teamMembers == null
            ? []
            : List<dynamic>.from(teamMembers!.map((x) => x.toJson())),
        "count": count,
        'statistics': statistics?.toJson(),
      };
}

class TeamStatistics {
  int? totalTeamMember;
  int? activeTeamMember;
  int? inactiveTeamMember;
  int? totalRoles;
  int? activeRoles;

  TeamStatistics({
    this.totalTeamMember,
    this.activeTeamMember,
    this.inactiveTeamMember,
    this.totalRoles,
    this.activeRoles,
  });

  TeamStatistics.fromJson(Map<String, dynamic> json) {
    totalTeamMember = json['total_team_members'] ?? json['totalTeamMember'] ?? json['total'];
    activeTeamMember = json['active_team_members'] ?? json['activeTeamMember'] ?? json['active'];
    inactiveTeamMember = json['inactive_team_members'] ?? json['inactiveTeamMember'] ?? json['inactive'];
    totalRoles = json['total_roles'] ?? json['totalRoles'];
    activeRoles = json['active_roles'] ?? json['activeRoles'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_team_members'] = totalTeamMember;
    data['active_team_members'] = activeTeamMember;
    data['inactive_team_members'] = inactiveTeamMember;
    data['total_roles'] = totalRoles;
    data['active_roles'] = activeRoles;
    return data;
  }
}

class TeamListData {
  String? id;
  String? userId;
  String? profileId;
  String? profileType;
  String? role;
  String? customRoleId;
  bool? active;
  String? createdAt;
  String? updatedAt;
  String? removedAt;

  // Compatibility fields
  String? firstName;
  String? lastName;
  String? emailId;
  String? mobileNumber;
  bool? get isActive => active;
  String? get profilePhotoUrl => null; // Placeholder for now
  String? get roleTitle => role;      // Alias role to roleTitle
  String? get functionalities => null; // Placeholder
  String? get teamRoleId => customRoleId;

  TeamListData({
    this.id,
    this.userId,
    this.profileId,
    this.profileType,
    this.role,
    this.customRoleId,
    this.active,
    this.createdAt,
    this.updatedAt,
    this.removedAt,
    this.firstName,
    this.lastName,
    this.emailId,
    this.mobileNumber,
  });

  TeamListData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    profileId = json['profileId'];
    profileType = json['profileType'];
    role = json['role'];
    customRoleId = json['customRoleId'];
    active = json['active'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    removedAt = json['removedAt'];
    firstName = json['first_name'] ?? json['firstName'];
    lastName = json['last_name'] ?? json['lastName'];
    emailId = json['email_id'] ?? json['email'];
    mobileNumber = json['mobile_number'] ?? json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['userId'] = userId;
    data['profileId'] = profileId;
    data['profileType'] = profileType;
    data['role'] = role;
    data['customRoleId'] = customRoleId;
    data['active'] = active;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['removedAt'] = removedAt;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = emailId;
    data['phone'] = mobileNumber;
    return data;
  }
}
