class GetToWhomeRes {
  bool? result;
  String? message;
  List<GetWhomeData>? data;

  GetToWhomeRes({this.result, this.message, this.data});

  GetToWhomeRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <GetWhomeData>[];
      json['data'].forEach((v) {
        data!.add(GetWhomeData.fromJson(v));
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

class GetWhomeData {
  String? withwhom;
  int? wId;

  GetWhomeData({this.withwhom, this.wId});

  GetWhomeData.fromJson(Map<String, dynamic> json) {
    withwhom = json['withwhom'];
    wId = json['WId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['withwhom'] = withwhom;
    data['WId'] = wId;
    return data;
  }
}
