// To parse this JSON data, do
//
//     final getSampleMasterResponse = getSampleMasterResponseFromJson(jsonString);

import 'dart:convert';

GetSampleMasterResponse getSampleMasterResponseFromJson(String str) => GetSampleMasterResponse.fromJson(json.decode(str));

String getSampleMasterResponseToJson(GetSampleMasterResponse data) => json.encode(data.toJson());

class GetSampleMasterResponse {
  bool result;
  String message;
  List<AllSample> data;

  GetSampleMasterResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetSampleMasterResponse.fromJson(Map<String, dynamic> json) => GetSampleMasterResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllSample>.from(json["data"].map((x) => AllSample.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllSample {
  String sampleName;
  int sampleId;
  String? quanity;
  String? category;
  String? categoryID;

  AllSample({
    required this.sampleName,
    required this.sampleId,
    this.quanity,
    this.category,
    this.categoryID
  });

  factory AllSample.fromJson(Map<String, dynamic> json) => AllSample(
    sampleName: json["SampleName"],
    sampleId: json["SampleId"],
  );

  Map<String, dynamic> toJson() => {
    "SampleName": sampleName,
    "SampleId": sampleId,
  };
}
