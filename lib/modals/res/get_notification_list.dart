class GetNotificationListRes {
  List<Data>? data;
  bool? getNotifications;
  String? result;
  int? totalCnt;

  GetNotificationListRes(
      {this.data, this.getNotifications, this.result, this.totalCnt});

  GetNotificationListRes.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
    getNotifications = json['getNotifications'];
    result = json['result'];
    totalCnt = json['total_cnt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['getNotifications'] = getNotifications;
    data['result'] = result;
    data['total_cnt'] = totalCnt;
    return data;
  }
}

class Data {
  String? id;
  String? employeeId;
  String? title;
  String? message;
  String? status;
  String? timestamp;

  Data(
      {this.id,
      this.employeeId,
      this.title,
      this.message,
      this.status,
      this.timestamp});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    employeeId = json['employee_id'];
    title = json['title'];
    message = json['message'];
    status = json['status'];
    timestamp = json['timestamp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['employee_id'] = employeeId;
    data['title'] = title;
    data['message'] = message;
    data['status'] = status;
    data['timestamp'] = timestamp;
    return data;
  }
}
