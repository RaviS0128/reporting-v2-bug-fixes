class LeavesListRes {
  bool? getLeaveCalculation;
  List<LeavesData>? data;
  List<LeaveHistory>? leaveHistory;
  String? result;
  String? error;

  LeavesListRes(
      {this.getLeaveCalculation,
      this.data,
      this.leaveHistory,
      this.result,
      this.error});

  LeavesListRes.fromJson(Map<String, dynamic> json) {
    getLeaveCalculation = json['getLeaveCalculation'];
    if (json['data'] != null) {
      data = <LeavesData>[];
      json['data'].forEach((v) {
        data!.add(LeavesData.fromJson(v));
      });
    }
    if (json['leave_history'] != null) {
      leaveHistory = <LeaveHistory>[];
      json['leave_history'].forEach((v) {
        leaveHistory!.add(LeaveHistory.fromJson(v));
      });
    }
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['getLeaveCalculation'] = getLeaveCalculation;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (leaveHistory != null) {
      data['leave_history'] =
          leaveHistory!.map((v) => v.toJson()).toList();
    }
    data['result'] = result;
    data['error'] = error;
    return data;
  }
}

class LeavesData {
  String? totalLeaves;
  int? leaveUsed;
  int? leaveBalance;
  int? leavePercentage;
  int? unpaidLeave;

  LeavesData(
      {this.totalLeaves,
      this.leaveUsed,
      this.leaveBalance,
      this.leavePercentage,
      this.unpaidLeave});

  LeavesData.fromJson(Map<String, dynamic> json) {
    totalLeaves = json['total_leaves'];
    leaveUsed = json['leave_used'];
    leaveBalance = json['leave_balance'];
    leavePercentage = json['leave_percentage'];
    unpaidLeave = json['unpaid_leave'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_leaves'] = totalLeaves;
    data['leave_used'] = leaveUsed;
    data['leave_balance'] = leaveBalance;
    data['leave_percentage'] = leavePercentage;
    data['unpaid_leave'] = unpaidLeave;
    return data;
  }
}

class LeaveHistory {
  int? casualLeave;
  int? sickLeave;
  int? workHome;

  LeaveHistory({this.casualLeave, this.sickLeave, this.workHome});

  LeaveHistory.fromJson(Map<String, dynamic> json) {
    casualLeave = json['casual_leave'];
    sickLeave = json['sick_leave'];
    workHome = json['work_home'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['casual_leave'] = casualLeave;
    data['sick_leave'] = sickLeave;
    data['work_home'] = workHome;
    return data;
  }
}
