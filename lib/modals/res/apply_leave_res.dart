class ApplyLeaveRes {
  List<Data>? data;
  bool? leaveRequest;
  String? result;
  String? error;

  ApplyLeaveRes({this.data, this.leaveRequest, this.result, this.error});

  ApplyLeaveRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
    leaveRequest = json['leave_request'];
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['leave_request'] = leaveRequest;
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
