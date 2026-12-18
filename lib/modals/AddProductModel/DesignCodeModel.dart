// To parse this JSON data, do
//
//     final getDesignCodeResponse = getDesignCodeResponseFromJson(jsonString);

import 'dart:convert';

GetDesignCodeResponse getDesignCodeResponseFromJson(String str) => GetDesignCodeResponse.fromJson(json.decode(str));

String getDesignCodeResponseToJson(GetDesignCodeResponse data) => json.encode(data.toJson());

class GetDesignCodeResponse {
  bool result;
  String message;
  List<AllDesgnCode> data;

  GetDesignCodeResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetDesignCodeResponse.fromJson(Map<String, dynamic> json) => GetDesignCodeResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllDesgnCode>.from(json["data"].map((x) => AllDesgnCode.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllDesgnCode {
  String designCodeName;
  int designCodeId;

  AllDesgnCode({
    required this.designCodeName,
    required this.designCodeId,
  });

  factory AllDesgnCode.fromJson(Map<String, dynamic> json) => AllDesgnCode(
    designCodeName: json["DesignCodeName"],
    designCodeId: json["DesignCodeId"],
  );

  Map<String, dynamic> toJson() => {
    "DesignCodeName": designCodeName,
    "DesignCodeId": designCodeId,
  };
}
