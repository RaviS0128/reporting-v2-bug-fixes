class ReportingLoginRes {
  bool? result;
  String? message;
  List<Data>? data;

  ReportingLoginRes({this.result, this.message, this.data});

  ReportingLoginRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? rId;
  int? IsSelfee;
  int? companyId;
  int? hQid;
  String? name;
  String? dOB;
  String? regDate;
  String? validTill;
  String? address;
  String? email;
  String? mobileNo;
  String? desigination;
  String? hQ;
  String? post;
  String loginId;
  int? status;
  String contactNo;
  String? qulification;
  String? CompanyLevel;

  Data({
    this.rId,
    this.IsSelfee,
    this.companyId,
    this.hQid,
    this.name,
    this.dOB,
    this.regDate,
    this.validTill,
    this.address,
    this.email,
    this.mobileNo,
    this.desigination,
    this.hQ,
    this.post,
    required this.loginId,
    this.status,
    required this.contactNo,
    this.qulification,
    this.CompanyLevel,
  });

  Data.fromJson(Map<String, dynamic> json)
      : loginId = json['LoginId'],
        contactNo = json['ContactNo'] {
    rId = json['RId'];
    IsSelfee = json['IsSelfee'];
    companyId = json['CompanyId'];
    hQid = json['HQid'];
    name = json['Name'];
    dOB = json['DOB'];
    regDate = json['RegDate'];
    validTill = json['valid_till'];
    address = json['Address'];
    email = json['Email'];
    mobileNo = json['ContactNo'];
    desigination = json['desigination'];
    hQ = json['HQ'];
    post = json['Post'];
    status = json['Status'];
    qulification = json['Qulification'];
    CompanyLevel = json['CompanyLevel'];
  }


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['RId'] = rId;
    data['IsSelfee'] = IsSelfee;
    data['CompanyId'] = companyId;
    data['HQid'] = hQid;
    data['Name'] = name;
    data['DOB'] = dOB;
    data['RegDate'] = regDate;
    data['valid_till'] = validTill;
    data['Address'] = address;
    data['Email'] = email;
    data['MobileNo'] = mobileNo;
    data['desigination'] = desigination;
    data['HQ'] = hQ;
    data['Post'] = post;
    data['LoginId'] = loginId;
    data['Status'] = status;
    data['ContactNo'] = contactNo;
    data['Qulification'] = qulification;
    data['CompanyLevel'] = CompanyLevel;
    return data;
  }
}
