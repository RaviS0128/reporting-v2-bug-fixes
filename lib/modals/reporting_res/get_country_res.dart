class GetCountryRes {
  bool? result;
  String? message;
  List<countryListData>? data;

  GetCountryRes({this.result, this.message, this.data});

  GetCountryRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <countryListData>[];
      json['data'].forEach((v) {
        data!.add(countryListData.fromJson(v));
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

class countryListData {
  int? countryId;
  String? country;

  countryListData({this.countryId, this.country});

  countryListData.fromJson(Map<String, dynamic> json) {
    countryId = json['CountryId'];
    country = json['Country'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['CountryId'] = countryId;
    data['Country'] = country;
    return data;
  }
}
