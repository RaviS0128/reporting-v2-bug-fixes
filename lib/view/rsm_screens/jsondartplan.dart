class JsonDartPlan {
  bool? result;
  String? message;
  List<dynamic>? data;

  JsonDartPlan({this.result, this.message, this.data});

  JsonDartPlan.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    data = json['data'] ?? [];
  }

  Map<String, dynamic> toJson() {
    return {
      'result': result,
      'message': message,
      'data': data,
    };
  }
}
