class AreaListRes {
  bool? result;
  String? message;
  List<AreaData>? data;

  AreaListRes({this.result, this.message, this.data});

  AreaListRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <AreaData>[];
      json['data'].forEach((v) {
        data!.add(AreaData.fromJson(v));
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

class AreaData {
  String? area;
  int? areaId;

  AreaData({this.area, this.areaId});

  AreaData.fromJson(Map<String, dynamic> json) {
    area = json['Area'];
    areaId = json['AreaId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Area'] = area;
    data['AreaId'] = areaId;
    return data;
  }
}
