class GetCityRes {
  bool? result;
  String? message;
  List<cityListData>? data;

  GetCityRes({this.result, this.message, this.data});

  GetCityRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <cityListData>[];
      json['data'].forEach((v) {
        data!.add(cityListData.fromJson(v));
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

class cityListData {
  int? cityId;
  String? city;

  cityListData({this.cityId, this.city});

  cityListData.fromJson(Map<String, dynamic> json) {
    cityId = json['CityId'];
    city = json['City'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['CityId'] = cityId;
    data['City'] = city;
    return data;
  }
}
