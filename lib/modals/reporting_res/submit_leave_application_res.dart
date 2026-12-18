class SubmitLeaveApplicationRes {
  bool? result;
  String? message;
  String? data;

  SubmitLeaveApplicationRes({this.result, this.message, this.data});

  SubmitLeaveApplicationRes.fromJson(Map<String, dynamic> json) {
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
