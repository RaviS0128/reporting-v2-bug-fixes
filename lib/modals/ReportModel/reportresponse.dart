// To parse this JSON data, do
//
//     final employeeRecordResponse = employeeRecordResponseFromJson(jsonString);

import 'dart:convert';

EmployeeRecordResponse employeeRecordResponseFromJson(String str) => EmployeeRecordResponse.fromJson(json.decode(str));

String employeeRecordResponseToJson(EmployeeRecordResponse data) => json.encode(data.toJson());

class EmployeeRecordResponse {
  bool result;
  String message;
  List<EmployeeReport> data;

  EmployeeRecordResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory EmployeeRecordResponse.fromJson(Map<String, dynamic> json) => EmployeeRecordResponse(
    result: json["result"],
    message: json["message"],
    data: List<EmployeeReport>.from(json["Data"].map((x) => EmployeeReport.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "Data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class EmployeeReport {
  int rptid;
  dynamic loginid;
  String areaname;
  String name;
  String clientType;
  String organization;
  String reportdate;
  String withwhom;
  String remark;
  String latitude;
  String longitude;
  List<Giftreport>? giftreports=[];
  List<Samplereport>? samplereports;
  List<Productreport>? productreports=[];

  EmployeeReport({
    required this.rptid,
    required this.loginid,
    required this.areaname,
    required this.name,
    required this.clientType,
    required this.organization,
    required this.reportdate,
    required this.withwhom,
    required this.remark,
    required this.latitude,
    required this.longitude,
    required this.giftreports,
    required this.samplereports,
    required this.productreports,
  });

  factory EmployeeReport.fromJson(Map<String, dynamic> json) => EmployeeReport(
    rptid: json["rptid"],
    loginid: json["loginid"],
    areaname: json["areaname"],
    name: json["name"],
    clientType: json["clientType"],
    organization: json["organization"],
    reportdate: json["reportdate"],
    withwhom: json["withwhom"],
    remark: json["remark"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    giftreports: json["giftreports"] == null ? [] : List<Giftreport>.from(json["giftreports"]!.map((x) => Giftreport.fromJson(x))),
    samplereports: json["samplereports"] == null ? [] : List<Samplereport>.from(json["samplereports"]!.map((x) => Samplereport.fromJson(x))),
    productreports: json["productreports"]==null?[]:List<Productreport>.from(json["productreports"].map((x) => Productreport.fromJson(x))),

  );

  Map<String, dynamic> toJson() => {
    "rptid": rptid,
    "loginid": loginid,
    "areaname": areaname,
    "name": name,
    "clientType": clientType,
    "organization": organization,
    "reportdate": reportdate,
    "withwhom": withwhom,
    "remark": remark,
    "latitude": latitude,
    "longitude": longitude,
    "giftreports": giftreports == null ? [] : List<dynamic>.from(giftreports!.map((x) => x.toJson())),
    "samplereports": samplereports == null ? [] : List<dynamic>.from(samplereports!.map((x) => x.toJson())),

  };
}


class Productreport {
  int rptid;
  int productid;
  String categoryname;
  String productname;
  dynamic productqty;
  dynamic productamount;
  dynamic totamount;

  Productreport({
    required this.rptid,
    required this.productid,
    required this.categoryname,
    required this.productname,
    required this.productqty,
    required this.productamount,
    required this.totamount,
  });

  factory Productreport.fromJson(Map<String, dynamic> json) => Productreport(
    rptid: json["rptid"],
    productid: json["productid"],
    categoryname: json["categoryname"],
    productname: json["productname"],
    productqty: json["productqty"],
    productamount: json["productamount"],
    totamount: json["totamount"],
  );

  Map<String, dynamic> toJson() => {
    "rptid": rptid,
    "productid": productid,
    "categoryname": categoryname,
    "productname": productname,
    "productqty": productqty,
    "productamount": productamount,
    "totamount": totamount,
  };
}

class Giftreport {
  int rptid;
  int giftid;
  String giftname;
  dynamic giftqty;

  Giftreport({
    required this.rptid,
    required this.giftid,
    required this.giftname,
    required this.giftqty,
  });

  factory Giftreport.fromJson(Map<String, dynamic> json) => Giftreport(
    rptid: json["rptid"],
    giftid: json["giftid"],
    giftname: json["giftname"],
    giftqty: json["giftqty"],
  );

  Map<String, dynamic> toJson() => {
    "rptid": rptid,
    "giftid": giftid,
    "giftname": giftname,
    "giftqty": giftqty,
  };
}

class Samplereport {
  int rptid;
  int sampleid;
  String categoryname;
  String samplename;
  dynamic sampleqty;

  Samplereport({
    required this.rptid,
    required this.sampleid,
    required this.categoryname,
    required this.samplename,
    required this.sampleqty,
  });

  factory Samplereport.fromJson(Map<String, dynamic> json) => Samplereport(
    rptid: json["rptid"],
    sampleid: json["sampleid"],
    categoryname: json["categoryname"],
    samplename: json["samplename"],
    sampleqty: json["sampleqty"],
  );

  Map<String, dynamic> toJson() => {
    "rptid": rptid,
    "sampleid": sampleid,
    "categoryname": categoryname,
    "samplename": samplename,
    "sampleqty": sampleqty,
  };
}
