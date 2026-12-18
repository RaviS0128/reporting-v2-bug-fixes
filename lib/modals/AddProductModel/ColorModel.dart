// To parse this JSON data, do
//
//     final getColorResponse = getColorResponseFromJson(jsonString);

import 'dart:convert';

GetColorResponse getColorResponseFromJson(String str) => GetColorResponse.fromJson(json.decode(str));

String getColorResponseToJson(GetColorResponse data) => json.encode(data.toJson());

class GetColorResponse {
  bool result;
  String message;
  List<AllColor> data;

  GetColorResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetColorResponse.fromJson(Map<String, dynamic> json) => GetColorResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllColor>.from(json["data"].map((x) => AllColor.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllColor {
  String colorName;
  int colorId;

  AllColor({
    required this.colorName,
    required this.colorId,
  });

  factory AllColor.fromJson(Map<String, dynamic> json) => AllColor(
    colorName: json["ColorName"],
    colorId: json["ColorId"],
  );

  Map<String, dynamic> toJson() => {
    "ColorName": colorName,
    "ColorId": colorId,
  };
}
