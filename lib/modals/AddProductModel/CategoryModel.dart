// To parse this JSON data, do
//
//     final getCategoryResponse = getCategoryResponseFromJson(jsonString);

import 'dart:convert';

GetCategoryResponse getCategoryResponseFromJson(String str) => GetCategoryResponse.fromJson(json.decode(str));

String getCategoryResponseToJson(GetCategoryResponse data) => json.encode(data.toJson());

class GetCategoryResponse {
  bool result;
  String message;
  List<ProductCategory> data;

  GetCategoryResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetCategoryResponse.fromJson(Map<String, dynamic> json) => GetCategoryResponse(
    result: json["result"],
    message: json["message"],
    data: List<ProductCategory>.from(json["data"].map((x) => ProductCategory.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class ProductCategory {
  String category;
  int categoryId;

  ProductCategory({
    required this.category,
    required this.categoryId,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) => ProductCategory(
    category: json["Category"],
    categoryId: json["CategoryId"],
  );

  Map<String, dynamic> toJson() => {
    "Category": category,
    "CategoryId": categoryId,
  };
}
