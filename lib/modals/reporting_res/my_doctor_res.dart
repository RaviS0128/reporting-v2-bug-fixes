class MyDoctorRes {
  bool? result;
  String? message;
  List<Data>? data;

  MyDoctorRes({this.result, this.message, this.data});

  // JSON Parsing: Ensure all fields are correctly mapped
  MyDoctorRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['Data'] != null) {
      data = <Data>[];
      json['Data'].forEach((v) {
        data!.add(Data.fromJson(v)); // Correctly map all fields
      });
    }
  }

  // Convert object to JSON for API request or other needs
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = {};
    jsonData['result'] = result;
    jsonData['message'] = message;
    if (data != null) {
      jsonData['Data'] = data!.map((v) => v.toJson()).toList(); // Ensure proper JSON conversion
    }
    return jsonData;
  }
}

class Data {
  String? RId; // Convert dId to String
  String? DRName;
  String? hospitalName;
  String? mobileNo;
  String? address; // Changed Null to String
  String? degree; // Changed Null to String
  String? Organization;
  String? Name;

  Data({
    this.RId,
    this.DRName,
    this.hospitalName,
    this.mobileNo,
    this.address,
    this.degree,
    this.Organization,
    this.Name,
  });

  // JSON Parsing: Convert integers to strings where necessary
  Data.fromJson(Map<String, dynamic> json) {
    RId = json['RId']?.toString(); // Convert int to String
    DRName = json['Name'];
    Name = json['Name'];
    hospitalName = json['HospitalName'];
    mobileNo = json['MobileNo'];
    address = json['Address'] ?? ""; // Provide default empty string for null
    degree = json['Degree'] ?? ""; // Provide default empty string for null
    Organization = json['Organization'] ?? "";
  }

  // Convert object to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = {};
    jsonData['RId'] = RId;
    jsonData['DRName'] = DRName;
    jsonData['Name'] = Name;
    jsonData['HospitalName'] = hospitalName;
    jsonData['MobileNo'] = mobileNo;
    jsonData['Address'] = address;
    jsonData['Degree'] = degree;
    jsonData['Organization'] = Organization;
    return jsonData;
  }
}
