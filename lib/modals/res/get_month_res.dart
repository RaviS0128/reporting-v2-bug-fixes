class GetMonthRes{
  bool? result;
  String? message;
  List<monthListData>? data;

  GetMonthRes({this.result, this.message, this.data});
  GetMonthRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <monthListData>[];
      json['data'].forEach((v) {
        data!.add(monthListData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}


class monthListData {
  String? Month;
  String? MId;

  monthListData({this.Month, this.MId});

  monthListData.fromJson(Map<String, dynamic> json) {
    Month = json['Month'];
    // Convert YId to String to avoid type errors
    MId = json['MId']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Month'] = Month;
    data['MId'] = MId;  // It's already a String
    return data;
  }
}
