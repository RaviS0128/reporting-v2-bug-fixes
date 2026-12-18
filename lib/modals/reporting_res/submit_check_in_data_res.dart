class SubmitCheckInDataRes {
  bool? result;
  String? message;
  String? data;

  SubmitCheckInDataRes({this.result, this.message, this.data});

  SubmitCheckInDataRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    data = json['Data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    data['Data'] = this.data;
    return data;
  }
}
