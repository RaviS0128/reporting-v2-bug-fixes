class DashBoardRes {
  bool? result;
  String? message;
  List<DashboardData>? data;

  DashBoardRes({this.result, this.message, this.data});

  DashBoardRes.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    message = json['message'];
    if (json['Data'] != null) {
      data = <DashboardData>[];
      json['Data'].forEach((v) {
        data!.add(DashboardData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = result;
    data['message'] = message;
    if (this.data != null) {
      data['Data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DashboardData {
  String? name;
  String? mobileno;
  String? designation;
  String? resign;
  String? hq;
  Null validity;
  String? dateofjoin;
  String? loginid;
  int? rId;
  String? address;
  List<Null>? newsnotice;

  DashboardData(
      {this.name,
      this.mobileno,
      this.designation,
      this.resign,
      this.hq,
      this.validity,
      this.dateofjoin,
      this.loginid,
      this.rId,
      this.address,
      this.newsnotice});

  DashboardData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    mobileno = json['mobileno'];
    designation = json['designation'];
    resign = json['resign'];
    hq = json['hq'];
    validity = json['validity'];
    dateofjoin = json['dateofjoin'];
    loginid = json['loginid'];
    rId = json['RId'];
    address = json['address'];
    if (json['newsnotice'] != null) {
      newsnotice = <Null>[];
      json['newsnotice'].forEach((v) {
        // newsnotice!.add(new Null.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['mobileno'] = mobileno;
    data['designation'] = designation;
    data['resign'] = resign;
    data['hq'] = hq;
    data['validity'] = validity;
    data['dateofjoin'] = dateofjoin;
    data['loginid'] = loginid;
    data['RId'] = rId;
    data['address'] = address;
    if (newsnotice != null) {
      // data['newsnotice'] = this.newsnotice!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
