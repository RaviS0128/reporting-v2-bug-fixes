class EditProfileRes {
  List<Null>? data;
  bool? editProfile;
  String? employeeId;
  String? result;
  String? error;

  EditProfileRes(
      {this.data, this.editProfile, this.employeeId, this.result, this.error});

  EditProfileRes.fromJson(Map<String, dynamic> json) {
   
    editProfile = json['edit_profile'];
    employeeId = json['employee_id'];
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
  
    data['edit_profile'] = editProfile;
    data['employee_id'] = employeeId;
    data['result'] = result;
    data['error'] = error;
    return data;
  }
}
