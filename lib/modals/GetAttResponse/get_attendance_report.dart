// To parse this JSON data, do
//
//     final GetAttendanceReport = GetAttendanceReportFromJson(jsonString);

import 'dart:convert';

GetAttendanceReport GetAttendanceReportFromJson(String str) => GetAttendanceReport.fromJson(json.decode(str));

String GetAttendanceReportToJson(GetAttendanceReport data) => json.encode(data.toJson());

class GetAttendanceReport {
  bool result;
  String message;
  List<AtendenceReport> data;

  GetAttendanceReport({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetAttendanceReport.fromJson(Map<String, dynamic> json) => GetAttendanceReport(
    result: json["result"],
    message: json["message"],
    data: List<AtendenceReport>.from(json["Data"].map((x) => AtendenceReport.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "Data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AtendenceReport {
  int attendanceId;
  String year;
  String month;
  DateTime clockintime;
  DateTime clockouttime;
  String workinghour;

  AtendenceReport({
    required this.attendanceId,
    required this.year,
    required this.month,
    required this.clockintime,
    required this.clockouttime,
    required this.workinghour,
  });

  factory AtendenceReport.fromJson(Map<String, dynamic> json) => AtendenceReport(
    attendanceId: json["AttendanceId"],
    year: json["year"],
    month: json["month"],
    clockintime: DateTime.parse(json["clockintime"]),
    clockouttime: DateTime.parse(json["clockouttime"]),
    workinghour: json["workinghour"],
  );

  Map<String, dynamic> toJson() => {
    "AttendanceId": attendanceId,
    "year": year,
    "month": month,
    "clockintime": clockintime.toIso8601String(),
    "clockouttime": clockouttime.toIso8601String(),
    "workinghour": workinghour,
  };
}
