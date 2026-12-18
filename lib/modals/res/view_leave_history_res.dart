class ViewLeaveHistoryRes {
  bool? getLeaveHistory;
  String? result;
  List<Data>? data;

  ViewLeaveHistoryRes({this.getLeaveHistory, this.result, this.data});

  ViewLeaveHistoryRes.fromJson(Map<String, dynamic> json) {
    getLeaveHistory = json['getLeaveHistory'];
    result = json['result'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['getLeaveHistory'] = getLeaveHistory;
    data['result'] = result;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? id;
  String? fromDate;
  String? toDate;
  String? appliedDuration;
  String? typeOfLeave;
  String? leaveReason;
  String? remarks;
  String? status;

  Data(
      {this.id,
      this.fromDate,
      this.toDate,
      this.appliedDuration,
      this.typeOfLeave,
      this.leaveReason,
      this.remarks,
      this.status});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromDate = json['from_date'];
    toDate = json['to_date'];
    appliedDuration = json['applied_duration'];
    typeOfLeave = json['type_of_leave'];
    leaveReason = json['leave_reason'];
    remarks = json['remarks'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['from_date'] = fromDate;
    data['to_date'] = toDate;
    data['applied_duration'] = appliedDuration;
    data['type_of_leave'] = typeOfLeave;
    data['leave_reason'] = leaveReason;
    data['remarks'] = remarks;
    data['status'] = status;
    return data;
  }
}
