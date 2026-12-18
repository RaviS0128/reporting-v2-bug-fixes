class GetYearRes{
  bool? result;
  String? message;
  List<yearListData>? data;

  GetYearRes({this.result, this.message, this.data});
  GetYearRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <yearListData>[];
      json['data'].forEach((v) {
        data!.add(yearListData.fromJson(v));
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


class yearListData {
  String? Year;
  String? YId;

  yearListData({this.Year, this.YId});

  yearListData.fromJson(Map<String, dynamic> json) {
    Year = json['Year'];
    // Convert YId to String to avoid type errors
    YId = json['YId']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Year'] = Year;
    data['YId'] = YId;  // It's already a String
    return data;
  }
}
