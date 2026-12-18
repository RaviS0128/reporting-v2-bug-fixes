class LoginRes {
  List<Null>? data;
  bool? login;
  String? result;
  String? username;
  String? name;
  String? mobile;
  String? email;
  String? userlevel;
  String? designation;
  String? employeeId;
  String? employeeName;
  String? filepath;
  String? companyName;
  String? companyLogo;
  String? companyAddress;
  String? employeeProfile;
  String? checkInTime;
  String? checkInDate;
  String? checkOutDate;
  String? checkOutTime;
  String?error;

  LoginRes(
      {this.data,
      this.login,
      this.result,
      this.username,
      this.name,
      this.mobile,
      this.email,
      this.userlevel,
      this.designation,
      this.employeeId,
      this.employeeName,
      this.filepath,
      this.companyName,
      this.companyLogo,
      this.companyAddress,
      this.employeeProfile,
      this.checkInTime,
      this.checkInDate,
      this.checkOutDate,
      this.checkOutTime,
      this.error,
      });

  LoginRes.fromJson(Map<String, dynamic> json) {
  
    login = json['login'];
    result = json['result'];
    username = json['username'];
    name = json['name'];
    mobile = json['mobile'];
    email = json['email'];
    userlevel = json['userlevel'];
    designation = json['designation'];
    employeeId = json['employee_id'];
    employeeName = json['employee_name'];
    filepath = json['filepath'];
    companyName = json['company_name'];
    companyLogo = json['company_logo'];
    companyAddress = json['company_address'];
    employeeProfile = json['employee_profile'];
    checkInTime = json['check_in_time'];
    checkInDate = json['check_in_date'];
    checkOutDate = json['check_out_date'];
    checkOutTime = json['check_out_time'];
    error=json["error"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
   
    data['login'] = login;
    data['result'] = result;
    data['username'] = username;
    data['name'] = name;
    data['mobile'] = mobile;
    data['email'] = email;
    data['userlevel'] = userlevel;
    data['designation'] = designation;
    data['employee_id'] = employeeId;
    data['employee_name'] = employeeName;
    data['filepath'] = filepath;
    data['company_name'] = companyName;
    data['company_logo'] = companyLogo;
    data['company_address'] = companyAddress;
    data['employee_profile'] = employeeProfile;
    data['check_in_time'] = checkInTime;
    data['check_in_date'] = checkInDate;
    data['check_out_date'] = checkOutDate;
    data['check_out_time'] = checkOutTime;
        data['error'] = error;

    return data;
  }
}
