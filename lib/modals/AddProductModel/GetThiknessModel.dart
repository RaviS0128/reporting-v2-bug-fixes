// To parse this JSON data, do
//
//     final getThiknessResponse = getThiknessResponseFromJson(jsonString);

import 'dart:convert';

GetThiknessResponse getThiknessResponseFromJson(String str) => GetThiknessResponse.fromJson(json.decode(str));

String getThiknessResponseToJson(GetThiknessResponse data) => json.encode(data.toJson());

class GetThiknessResponse {
  bool result;
  String message;
  List<AllThikness> data;

  GetThiknessResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetThiknessResponse.fromJson(Map<String, dynamic> json) => GetThiknessResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllThikness>.from(json["data"].map((x) => AllThikness.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllThikness {
  String thiknessName;
  int thiknessId;

  AllThikness({
    required this.thiknessName,
    required this.thiknessId,
  });

  factory AllThikness.fromJson(Map<String, dynamic> json) => AllThikness(
    thiknessName: json["ThiknessName"],
    thiknessId: json["ThiknessId"],
  );

  Map<String, dynamic> toJson() => {
    "ThiknessName": thiknessName,
    "ThiknessId": thiknessId,
  };
}
