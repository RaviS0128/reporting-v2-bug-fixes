class MyChemistRes {
  bool? result;
  String? message;
  List<Data>? data;

  MyChemistRes({this.result, this.message, this.data});

  // JSON Parsing: Ensure all fields are correctly mapped
  MyChemistRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['Data'] != null) {
      data = <Data>[];
      json['Data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  // Convert object to JSON for API request or other needs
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
  String? chemistName;
  String? firmName;
  String? mobileNo;
  String? cId; // cId is converted to String here

  Data({this.chemistName, this.firmName, this.mobileNo, this.cId});

  // JSON Parsing: Convert integers to strings where necessary
  Data.fromJson(Map<String, dynamic> json) {
    chemistName = json['ChemistName'];
    firmName = json['FirmName'];
    mobileNo = json['MobileNo'];
    cId = json['CId']?.toString(); // Convert to String to avoid type issues
  }

  // Convert object to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ChemistName'] = chemistName;
    data['FirmName'] = firmName;
    data['MobileNo'] = mobileNo;
    data['CId'] = cId; // Already a String, no need to convert back
    return data;
  }
}
