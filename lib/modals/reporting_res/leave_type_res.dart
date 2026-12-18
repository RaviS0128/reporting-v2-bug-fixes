class LeaveTypeRes {
  bool? result;
  String? message;
  List<LeaveData>? data;

  LeaveTypeRes({this.result, this.message, this.data});

  LeaveTypeRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <LeaveData>[];
      json['data'].forEach((v) {
        data!.add(LeaveData.fromJson(v));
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

class LeaveData {
  String? leaveType;
  int? lId;

  LeaveData({this.leaveType, this.lId});

  LeaveData.fromJson(Map<String, dynamic> json) {
    leaveType = json['LeaveType'];
    lId = json['LId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['LeaveType'] = leaveType;
    data['LId'] = lId;
    return data;
  }
}
