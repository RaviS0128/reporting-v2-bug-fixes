class ProfileDataRes {
  bool? profileData;
  String? result;
  String? name;
  String? employeeId;
  String? userlevel;
  String? designation;
  String? mobile;
  String? email;
  String? employeeProfile;
  String? employeeProfilePath;
  String? error;

  ProfileDataRes(
      {this.profileData,
      this.result,
      this.name,
      this.employeeId,
      this.userlevel,
      this.designation,
      this.mobile,
      this.email,
      this.employeeProfile,
      this.employeeProfilePath,
      this.error
      });

  ProfileDataRes.fromJson(Map<String, dynamic> json) {
    profileData = json['profileData'];
    result = json['result'];
    name = json['name'];
    employeeId = json['employee_id'];
    userlevel = json['userlevel'];
    designation = json['designation'];
    mobile = json['mobile'];
    email = json['email'];
    employeeProfile = json['employee_profile'];
    employeeProfilePath = json['employee_profile_path'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['profileData'] = profileData;
    data['result'] = result;
    data['name'] = name;
    data['employee_id'] = employeeId;
    data['userlevel'] = userlevel;
    data['designation'] = designation;
    data['mobile'] = mobile;
    data['email'] = email;
    data['employee_profile'] = employeeProfile;
    data['employee_profile_path'] = employeeProfilePath;
        data['error'] = error;

    return data;
  }
}
