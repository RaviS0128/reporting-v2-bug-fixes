class TourReportRes {
  bool? result;
  String? message;
  List<Data>? data;

  TourReportRes({this.result, this.message, this.data});

  TourReportRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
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

class Data {
  String? place;
  String? tdate;
  String? fdate;
  String? totaldays;
  String? remark;

  Data({this.place, this.tdate, this.fdate, this.totaldays, this.remark});

  Data.fromJson(Map<String, dynamic> json) {
    place = json['place'];
    tdate = json['tdate'];
    fdate = json['fdate'];
    totaldays = json['totaldays'];
    remark = json['remark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['place'] = place;
    data['tdate'] = tdate;
    data['fdate'] = fdate;
    data['totaldays'] = totaldays;
    data['remark'] = remark;
    return data;
  }
}
