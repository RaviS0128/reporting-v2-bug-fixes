// To parse this JSON data, do
//
//     final getProductResponse = getProductResponseFromJson(jsonString);

import 'dart:convert';

GetProductResponse getProductResponseFromJson(String str) => GetProductResponse.fromJson(json.decode(str));

String getProductResponseToJson(GetProductResponse data) => json.encode(data.toJson());

class GetProductResponse {
  bool result;
  String message;
  List<AllProduct> data;
  String? savedate="";

  GetProductResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetProductResponse.fromJson(Map<String, dynamic> json) => GetProductResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllProduct>.from(json["data"].map((x) => AllProduct.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllProduct {
  String productName;
  int productId;
  dynamic mrp;
  dynamic rate;
  String? categoryName;
  String? categoryId;
  String? quantity;
  String? total;


  AllProduct({
    required this.productName,
    required this.productId,
    required this.mrp,
    required this.rate,
    this.categoryId,
    this.categoryName,
    this.total,
    this.quantity
  });

  factory AllProduct.fromJson(Map<String, dynamic> json) => AllProduct(
    productName: json["ProductName"],
    productId: json["ProductId"],
    mrp: json["Mrp"],
    rate: json["Rate"],
  );

  Map<String, dynamic> toJson() => {
    "ProductName": productName,
    "ProductId": productId,
    "Mrp": mrp,
    "Rate": rate,
  };
}
