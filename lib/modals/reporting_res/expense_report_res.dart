class ExpenseReportRes {
  bool? result;
  String? message;
  List<Data>? data;

  ExpenseReportRes({this.result, this.message, this.data});

  ExpenseReportRes.fromJson(Map<String, dynamic> json) {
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
  String? placefrom;
  String? placeto;
  String? mode;
  String? workdate;
  String? allowance;
  Null fare;
  Null distance;
  String? misamount;
  String? totalamount;
  String? deduction;
  String? grandtotal;
  String? remark;

  Data(
      {this.placefrom,
      this.placeto,
      this.mode,
      this.workdate,
      this.allowance,
      this.fare,
      this.distance,
      this.misamount,
      this.totalamount,
      this.deduction,
      this.grandtotal,
      this.remark});

  Data.fromJson(Map<String, dynamic> json) {
    placefrom = json['placefrom'];
    placeto = json['placeto'];
    mode = json['mode'];
    workdate = json['workdate'];
    allowance = json['allowance'];
    fare = json['fare'];
    distance = json['distance'];
    misamount = json['misamount'];
    totalamount = json['totalamount'];
    deduction = json['deduction'];
    grandtotal = json['grandtotal'];
    remark = json['remark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['placefrom'] = placefrom;
    data['placeto'] = placeto;
    data['mode'] = mode;
    data['workdate'] = workdate;
    data['allowance'] = allowance;
    data['fare'] = fare;
    data['distance'] = distance;
    data['misamount'] = misamount;
    data['totalamount'] = totalamount;
    data['deduction'] = deduction;
    data['grandtotal'] = grandtotal;
    data['remark'] = remark;
    return data;
  }
}
