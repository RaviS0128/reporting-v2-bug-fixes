class GetTypeRes {
  bool? result;
  String? message;
  List<typeListData>? data;

  GetTypeRes({this.result, this.message, this.data});

  GetTypeRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['data'] != null) {
      data = <typeListData>[];
      json['data'].forEach((v) {
        data!.add(typeListData.fromJson(v));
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

class typeListData {
  String? typeName;
  int? type;
  int? companyId;

  typeListData({this.typeName, this.type, this.companyId});

  typeListData.fromJson(Map<String, dynamic> json) {
    typeName = json['TypeName'];
    type = json['Type'];
    companyId = json['CompanyId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TypeName'] = typeName;
    data['Type'] = type;
    data['CompanyId'] = companyId;
    return data;
  }
}
