// To parse this JSON data, do
//
//     final allEmployeeResponse = allEmployeeResponseFromJson(jsonString);

import 'dart:convert';

AllEmployeeResponse allEmployeeResponseFromJson(String str) => AllEmployeeResponse.fromJson(json.decode(str));

String allEmployeeResponseToJson(AllEmployeeResponse data) => json.encode(data.toJson());

class AllEmployeeResponse {
  bool result;
  String message;
  List<Employess> data;

  AllEmployeeResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory AllEmployeeResponse.fromJson(Map<String, dynamic> json) => AllEmployeeResponse(
    result: json["result"],
    message: json["message"],
    data: List<Employess>.from(json["Data"].map((x) => Employess.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "Data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Employess {
  String empName;
  int rid;

  Employess({
    required this.empName,
    required this.rid,
  });

  factory Employess.fromJson(Map<String, dynamic> json) => Employess(
    empName: json["EmpName"],
    rid: json["Rid"],
  );

  Map<String, dynamic> toJson() => {
    "EmpName": empName,
    "Rid": rid,
  };
}
