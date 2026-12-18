class GetWorkStatusRes {
  List<Data>? data;
  bool? getWorkStatus;
  String? result;
  String? error;

  GetWorkStatusRes({this.data, this.getWorkStatus, this.result, this.error});

  GetWorkStatusRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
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

class Data {
  String? id;
  String? name;
  String? delFlag;

  Data({this.id, this.name, this.delFlag});

  Data.fromJson(Map<String, dynamic> json) {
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
