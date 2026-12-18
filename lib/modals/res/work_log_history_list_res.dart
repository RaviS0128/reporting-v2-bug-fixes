class WorklogHistoryListRes {
  List<HistoryData>? data;
  bool? getWorkLogHistory;
  String? month;
  String? year;
  String? result;
  String? error;

  WorklogHistoryListRes(
      {this.data,
      this.getWorkLogHistory,
      this.month,
      this.year,
      this.result,
      this.error});

  WorklogHistoryListRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <HistoryData>[];
      json['data'].forEach((v) {
        data!.add(HistoryData.fromJson(v));
      });
    }
    getWorkLogHistory = json['getWorkLogHistory'];
    month = json['month'];
    year = json['Year'];
    result = json['result'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['getWorkLogHistory'] = getWorkLogHistory;
    data['month'] = month;
    data['Year'] = year;
    data['result'] = result;
    data['error'] = error;
    return data;
  }
}

class HistoryData {
  String? date;
  String? workType;
  String? workRelated;
  String? project;
  String? status;
  String? submittedOn;

  HistoryData(
      {this.date,
      this.workType,
      this.workRelated,
      this.project,
      this.status,
      this.submittedOn});

  HistoryData.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    workType = json['work_type'];
    workRelated = json['work_related'];
    project = json['project'];
    status = json['status'];
    submittedOn = json['submitted_on'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['work_type'] = workType;
    data['work_related'] = workRelated;
    data['project'] = project;
    data['status'] = status;
    data['submitted_on'] = submittedOn;
    return data;
  }
}
