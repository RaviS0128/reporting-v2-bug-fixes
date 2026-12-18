// To parse this JSON data, do
//
//     final getAttStatus = getAttStatusFromJson(jsonString);

import 'dart:convert';

GetAttStatus getAttStatusFromJson(String str) => GetAttStatus.fromJson(json.decode(str));

String getAttStatusToJson(GetAttStatus data) => json.encode(data.toJson());

class GetAttStatus {
  bool result;
  String message;
  List<Atendence> data;

  GetAttStatus({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetAttStatus.fromJson(Map<String, dynamic> json) => GetAttStatus(
    result: json["result"],
    message: json["message"],
    data: List<Atendence>.from(json["Data"].map((x) => Atendence.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "Data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Atendence {
  int attIn;
  int attOut;
  String? clockinTime;
  String? clockoutTime;

  Atendence({
    required this.attIn,
    required this.attOut,
    required this.clockinTime,
    required this.clockoutTime,
  });

  factory Atendence.fromJson(Map<String, dynamic> json) => Atendence(
    attIn: json["att_in"],
    attOut: json["att_out"],
    clockinTime: json["clockinTime"],
    clockoutTime: json["clockoutTime"],
  );

  Map<String, dynamic> toJson() => {
    "att_in": attIn,
    "att_out": attOut,
    "clockinTime": clockinTime,
    "clockoutTime": clockoutTime,
  };
}
