class WorklogStatusListRes {
  List<StatusData>? data;
  bool? getWorkStatus;
  String? result;
  String? error;

  WorklogStatusListRes(
      {this.data, this.getWorkStatus, this.result, this.error});

  WorklogStatusListRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <StatusData>[];
      json['data'].forEach((v) {
        data!.add(StatusData.fromJson(v));
      });
    }
    getWorkStatus = json['getWorkStatus'];
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['getWorkStatus'] = getWorkStatus;
    data['result'] = result;
    data['error'] = error;
    return data;
  }
}

class StatusData {
  String? id;
  String? name;
  String? delFlag;

  StatusData({this.id, this.name, this.delFlag});

  StatusData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    delFlag = json['del_flag'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['del_flag'] = delFlag;
    return data;
  }
}
