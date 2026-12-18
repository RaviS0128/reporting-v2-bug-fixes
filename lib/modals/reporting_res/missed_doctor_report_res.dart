class MissedDoctorReportRes {
  bool? result;
  String? message;
  List<Data>? data;

  MissedDoctorReportRes({this.result, this.message, this.data});

  MissedDoctorReportRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['Data'] != null) {
      data = <Data>[];
      json['Data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    if (this.data != null) {
      data['Data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? Name;
  String? Organization;
  String? address;
  String? mobileNo;

  Data({this.Name, this.Organization, this.address, this.mobileNo});

  Data.fromJson(Map<String, dynamic> json) {
    Name = json['Name'];
    Organization = json['Organization'];
    address = json['Address'];
    mobileNo = json['MobileNo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Name'] = Name;
    data['Organization'] = Organization;
    data['Address'] = address;
    data['MobileNo'] = mobileNo;
    return data;
  }
}
