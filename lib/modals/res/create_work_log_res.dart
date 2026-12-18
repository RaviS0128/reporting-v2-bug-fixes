class CreateWorklogRes {
  List<Data>? data;
  bool? insertWorkLog;
  String? result;
  String? error;

  CreateWorklogRes({this.data, this.insertWorkLog, this.result, this.error});

  CreateWorklogRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
    insertWorkLog = json['insertWorkLog'];
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['insertWorkLog'] = insertWorkLog;
    data['result'] = result;
    data['error'] = error;
    return data;
  }
}

class Data {
  String? employeeId;

  Data({this.employeeId});

  Data.fromJson(Map<String, dynamic> json) {
    employeeId = json['employee_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['employee_id'] = employeeId;
    return data;
  }
}
