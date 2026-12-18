class PlanModel {
 
  final String did;
  final String type;
  final String month;
  final String week;
  final String dodate;
  final String day;
  final String year;
  final String remark;
  final String companyId;

  PlanModel({
   
    required this.did,
    required this.type,
    required this.month,
    required this.week,
    required this.dodate,
    required this.day,
    required this.year,
    required this.remark,
    required this.companyId,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
     
      did: json['Did'] ?? '',
      type: json['Type'] ?? '',
      month: json['month'] ?? '',
      week: json['week'] ?? '',
      dodate: json['Dodate'] ?? '',
      day: json['day'] ?? '',
      year: json['year'] ?? '',
      remark: json['remark'] ?? '',
      companyId: json['companyId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
     
      'Did': did,
      'Type': type,
      'month': month,
      'week': week,
      'Dodate': dodate,
      'day': day,
      'year': year,
      'remark': remark,
      'companyId': companyId,
    };
  }
}
