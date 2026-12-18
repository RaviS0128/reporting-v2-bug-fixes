// To parse this JSON data, do
//
//     final getSizeResponse = getSizeResponseFromJson(jsonString);

import 'dart:convert';

GetSizeResponse getSizeResponseFromJson(String str) => GetSizeResponse.fromJson(json.decode(str));

String getSizeResponseToJson(GetSizeResponse data) => json.encode(data.toJson());

class GetSizeResponse {
  bool result;
  String message;
  List<AllSize> data;

  GetSizeResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetSizeResponse.fromJson(Map<String, dynamic> json) => GetSizeResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllSize>.from(json["data"].map((x) => AllSize.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllSize {
  String sizeName;
  int sizeId;

  AllSize({
    required this.sizeName,
    required this.sizeId,
  });

  factory AllSize.fromJson(Map<String, dynamic> json) => AllSize(
    sizeName: json["SizeName"],
    sizeId: json["SizeId"],
  );

  Map<String, dynamic> toJson() => {
    "SizeName": sizeName,
    "SizeId": sizeId,
  };
}
