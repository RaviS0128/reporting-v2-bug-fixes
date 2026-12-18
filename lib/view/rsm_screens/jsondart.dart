class JsonDart {
  bool? result;
  String? message;
  List<Data> data;

  JsonDart({this.result, this.message, List<Data>? data})
      : data = data ?? []; // Ensure `data` is always a list

  factory JsonDart.fromJson(Map<String, dynamic> json) {
    return JsonDart(
      result: json['result'] as bool?,
      message: json['message'] as String?,
      data: (json['Data'] != null && json['Data'] is List)
          ? (json['Data'] as List).map((v) => Data.fromJson(v)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'result': result,
      'message': message,
      'Data': data.map((v) => v.toJson()).toList(),
    };
  }
}

class Data {
  int? planId;
  String? type;
  String? areaname;
  String? name;
  String? year;
  String? month;
  String? day;
  String? remark;
  String? plandate;

  Data({
    this.planId,
    this.type,
    this.areaname,
    this.name,
    this.year,
    this.month,
    this.day,
    this.remark,
    this.plandate,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      planId: json['planId'] as int?,
      type: json['type'] as String?,
      areaname: json['areaname'] as String?,
      name: json['Name'] as String?,
      year: json['year'] as String?,
      month: json['month'] as String?,
      day: json['day'] as String?,
      remark: json['remark'] as String?,
      plandate: json['Plandate'] as String?, // Keep field name consistent
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'planId': planId,
      'type': type,
      'areaname': areaname,
      'Name': name,
      'year': year,
      'month': month,
      'day': day,
      'remark': remark,
      'Plandate': plandate, // Keep field name consistent
    };
  }
}
