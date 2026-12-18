class GetCheckInDataRes {
  bool? result;
  String? message;
  List<GetData>? data;

  GetCheckInDataRes({this.result, this.message, this.data});

  GetCheckInDataRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['Data'] != null) {
      data = <GetData>[];
      json['Data'].forEach((v) {
        data!.add(GetData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    if (this.data != null) {
      data['Data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetData {
  int? type;
  String? latitudeIn;
  String? longitudeIn;
  String? addressIn;
  double? locdateIn;
  int? checkIn;
  int? checkOut;
  int? ClientId;
  int? areaId;

  GetData(
      {this.type,
      this.latitudeIn,
      this.longitudeIn,
      this.addressIn,
      this.locdateIn,
      this.checkIn,
      this.checkOut,
      this.ClientId,
      this.areaId});

  GetData.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    latitudeIn = json['latitude_In'];
    longitudeIn = json['longitude_In'];
    addressIn = json['Address_In'];
    locdateIn = json['locdate_In'];
    checkIn = json['check_in'];
    checkOut = json['check_out'];
    ClientId = json['ClientId'];
    areaId = json['AreaId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['latitude_In'] = latitudeIn;
    data['longitude_In'] = longitudeIn;
    data['Address_In'] = addressIn;
    data['locdate_In'] = locdateIn;
    data['check_in'] = checkIn;
    data['check_out'] = checkOut;
    data['DocId'] = ClientId;
    data['AreaId'] = areaId;
    return data;
  }
}
