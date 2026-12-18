// To parse this JSON data, do
//
//     final getBrandResponse = getBrandResponseFromJson(jsonString);

import 'dart:convert';

GetBrandResponse getBrandResponseFromJson(String str) => GetBrandResponse.fromJson(json.decode(str));

String getBrandResponseToJson(GetBrandResponse data) => json.encode(data.toJson());

class GetBrandResponse {
  bool result;
  String message;
  List<AllBrand> data;

  GetBrandResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetBrandResponse.fromJson(Map<String, dynamic> json) => GetBrandResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllBrand>.from(json["data"].map((x) => AllBrand.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllBrand {
  String brandName;
  int brandId;

  AllBrand({
    required this.brandName,
    required this.brandId,
  });

  factory AllBrand.fromJson(Map<String, dynamic> json) => AllBrand(
    brandName: json["BrandName"],
    brandId: json["BrandId"],
  );

  Map<String, dynamic> toJson() => {
    "BrandName": brandName,
    "BrandId": brandId,
  };
}
