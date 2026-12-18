class GetStateRes {
  bool? result;
  String? message;
  List<stateListData>? data;

  GetStateRes({this.result, this.message, this.data});

  GetStateRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <stateListData>[];
      json['data'].forEach((v) {
        data!.add(stateListData.fromJson(v));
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

class stateListData {
  int? stateId;
  String? state;

  stateListData({this.stateId, this.state});

  stateListData.fromJson(Map<String, dynamic> json) {
    stateId = json['StateId'];
    state = json['State'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['StateId'] = stateId;
    data['State'] = state;
    return data;
  }
}
