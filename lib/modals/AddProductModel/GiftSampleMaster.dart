// To parse this JSON data, do
//
//     final getGiftMaserResponse = getGiftMaserResponseFromJson(jsonString);

import 'dart:convert';

GetGiftMaserResponse getGiftMaserResponseFromJson(String str) => GetGiftMaserResponse.fromJson(json.decode(str));

String getGiftMaserResponseToJson(GetGiftMaserResponse data) => json.encode(data.toJson());

class GetGiftMaserResponse {
  bool result;
  String message;
  List<AllGift> data;

  GetGiftMaserResponse({
    required this.result,
    required this.message,
    required this.data,
  });

  factory GetGiftMaserResponse.fromJson(Map<String, dynamic> json) => GetGiftMaserResponse(
    result: json["result"],
    message: json["message"],
    data: List<AllGift>.from(json["data"].map((x) => AllGift.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "result": result,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllGift {
  String giftName;
  int giftId;
  String? quantitiy;

  AllGift({
    required this.giftName,
    required this.giftId,
    this.quantitiy
  });

  factory AllGift.fromJson(Map<String, dynamic> json) => AllGift(
    giftName: json["GiftName"],
    giftId: json["GiftId"],
  );

  Map<String, dynamic> toJson() => {
    "GiftName": giftName,
    "GiftId": giftId,
  };
}
