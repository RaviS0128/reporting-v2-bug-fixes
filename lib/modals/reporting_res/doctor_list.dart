class DoctorListRes {
  bool? result;
  String? message;
  List<DoctorData>? data;

  DoctorListRes({this.result, this.message, this.data});

  DoctorListRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <DoctorData>[];
      json['data'].forEach((v) {
        data!.add(DoctorData.fromJson(v));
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

class DoctorData {
  String? DRName;
  String? Name;
  dynamic ClientId;
  String? hospitalName;
  String? mobileNo;
  String? address;
  String? degree;

  DoctorData(
      {this.DRName,
        this.Name,
      this.ClientId,
      this.hospitalName,
      this.mobileNo,
      this.address,
      this.degree, required String dName});

  DoctorData.fromJson(Map<String, dynamic> json) {
    DRName = json['DRName'];
    Name = json['Name'];
    ClientId = json['ClientId'];
    hospitalName = json['HospitalName'];
    mobileNo = json['MobileNo'];
    address = json['Address'];
    degree = json['Degree'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['DRName'] = DRName;
    data['Name'] = Name;
    data['ClientId'] = ClientId;
    data['HospitalName'] = hospitalName;
    data['MobileNo'] = mobileNo;
    data['Address'] = address;
    data['Degree'] = degree;
    return data;
  }
}
