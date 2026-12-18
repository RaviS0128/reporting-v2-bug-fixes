import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../components/cDropDown.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class ViewPlanScreen extends StatefulWidget {
  const ViewPlanScreen({super.key});

  @override
  _ViewPlanScreenState createState() => _ViewPlanScreenState();
}

class _ViewPlanScreenState extends State<ViewPlanScreen> {
  Future<List<Plan>>? futurePlans;
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();
  final RId = Preferences.getRId();
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);
  GetTypeRes? _getTypeRes;
  List<Plan> plans = [];

  @override
  void initState() {
    super.initState();
    getTypeListApi();
    // fetchMonths();
    // fetchYears();
  }

  String apiUrl = "http://raviestaps-002-site18.gtempurl.com/app/getmonth/";

// ValueNotifiers
  Future<List<MonthModel>>? FuturemonthList;
 // ValueNotifier<int?> selectedMonth = ValueNotifier(null);

// Model class for Month

// Function to fetch months from API
  Future<void> fetchMonths() async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          // 'MId': "mId" ?? "", // Send valid MId (or remove if not needed)
          // 'Month': '2' // Replace with dynamic month selection if required
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['result'] == true) {
          List<MonthModel> months = (data['data'] as List)
              .map((json) => MonthModel.fromJson(json))
              .toList();
          monthList.value = months;
        } else {
          print("Failed to fetch months: ${data['message']}");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching months: $e");
    }
  }



// ValueNotifiers
  Future<List<YearModel>>? FutureyearList;
 // ValueNotifier<int?> selectedMonth = ValueNotifier(null);

// Model class for Month

// Function to fetch months from API
  Future<void> fetchYears() async {
    try {
      final response = await http.post(
        Uri.parse("http://raviestaps-002-site18.gtempurl.com/app/getyear/"),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
        
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['result'] == true) {
          List<YearModel> years = (data['data'] as List)
              .map((json) => YearModel.fromJson(json))
              .toList();
          yearsList.value = years;
        } else {
          print("Failed to fetch years: ${data['message']}");
        }
      } else {
        print("Error: Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching years: $e");
    }
  }





  Future<List<Plan>> fetchPlans() async {
    final response = await http.post(
      Uri.parse('http://raviestaps-002-site18.gtempurl.com/app/allplanlists/'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {
        'Rid': RId, 
        // 'month': selectedMonth.value.toString(),
      'month': '1',
        'type': _selectOrg.value!.type.toString(),
        // 'year': _selectedYear.value.toString(),
      'year': '1',
        'companyId': companyID,
      },
    );
    print("response::::::::::::::::::::::>>");
    print(response.toString());

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['result'] == true) {
        List<dynamic> plansJson = data['Data'];
        return plansJson.map((json) => Plan.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load plans");
      }
    } else {
      throw Exception("Failed to connect to server");
    }
  }

  Widget _selectTypeWidget() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.home_work_outlined, color: cblueColor),
              hGap(5),
              Text('Client Type')
            ],
          ),
          vGap(10),
          ValueListenableBuilder(
            valueListenable: _selectOrg,
            builder: (context, value, child) {
              return CDropdownButton(
                borderRadius: BorderRadius.circular(8),
                value: _selectOrg.value?.typeName ?? "",
                onChanged: (v) {
                  var selectedType = _getTypeRes?.data?.firstWhere(
                    (e) => e.typeName == v,
                    orElse: () => typeListData(typeName: "", type: 0),
                  );

                  if (selectedType?.type != 0) {
                    _selectOrg.value = selectedType;
                     print(selectedType!.toJson().toString());
                  }
                },
                items: _getTypeRes?.data
                    ?.map((e) => DropdownMenuItem(
                          value: e.typeName,
                          child: Text(
                            e.typeName ?? "",
                            style:
                                TextStyles.getSubTita12(textColor: cBlackColor),
                          ),
                        ))
                    .toList(),
                hintText: Text(
                  'Select Type',
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ),
                hint: Text(''),
              );
            },
          ),
        ],
      ),
    );
  }

  // API call to fetch type list
  Future<void> getTypeListApi() async {
    _isLoading.value = true;
    try {
      final typePayload = {"companyId": companyID??"" };
      Response typeResponse = await Dio().post(
        Endpoints.GET_TYPE,
        data: typePayload,
      );
      if (typeResponse.data['result'] == true) {
        setState(() {
          _getTypeRes = GetTypeRes.fromJson(typeResponse.data);
        });
      } else {
        showErrorMessage(
            context, typeResponse.data['message'] ?? 'No data found');
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred while fetching types!");
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text("View Plans")),
        body: Column(children: [
          _selectTypeWidget(),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _selectMonthWidget(),
              SizedBox(width: 10),
              _selectYearWidget(),
            ],
          ),
          SizedBox(height: 10),
          ElevatedButton(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Colors.grey.shade200),
            ),
         onPressed: () async {
  var selectedTypeId = _selectOrg.value?.type;
  var selectedMonthId = selectedMonth.value;
  var selectedYearId = _selectedYear.value;

  if (selectedTypeId != null && selectedMonthId != null && selectedYearId != null) {
    try {
      // Fetch all required data in parallel
      await Future.wait([
        fetchPlans(),
      
      ]);

      // Update state after fetching data
      setState(() {
         fetchPlans();
      // Assuming lists are stored in state
      });
    } catch (e) {
      print("Error fetching data: $e");
    }
  }




              print("Selected Type ID: $selectedTypeId");
              print("selected month ID:$selectedMonthId");
              print("selected Year ID:$selectedYearId");
              print("selected Company ID:$companyID");
            },
            child: Text(
              "     Submit     ",
              style: TextStyle(
                  color: cblueColor, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          SizedBox(
            height: 10,
          ),
          SizedBox(
            height:  MediaQuery.of(context).size.height/1.8,
            child: ListView.builder(
               itemCount: plans.length,
               shrinkWrap: true,
               primary: true,
               itemBuilder: (context, index) {
                 return Card(
                     shape: RoundedRectangleBorder(
                       borderRadius:
                           BorderRadius.all(Radius.circular(10)),
                     ),
                     shadowColor: cblueColor,
                     elevation: 8,
                     color: cblueColor,
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       crossAxisAlignment:
                           CrossAxisAlignment.center,
                       children: [
                         // First part with a different color
                         Expanded(
                           flex: 1,
                           child: Container(
                             height: 135,
                             padding: EdgeInsets.all(10),
                             decoration: BoxDecoration(
                                 borderRadius: BorderRadius.only(
                                   topLeft: Radius.circular(10),
                                   bottomLeft: Radius.circular(10),
                                 ),
                                 color: cblueColor),
                             // Blue Background
                             child: Column(
                               crossAxisAlignment:
                                   CrossAxisAlignment.start,
                               children: [
                                 Text(
                                   plans[index].name[0],
                                   style: TextStyle(
                                       color: Colors.white,
                                       fontWeight: FontWeight.bold,
                                       fontSize: 24),
                                 ),
                                 Divider(
                                   color: Colors.grey.shade600,
                                 ),
                                 Text(
                                   plans[index].name,
                                   style: TextStyle(
                                     color: const Color.fromARGB(
                                         184, 255, 255, 255),
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                                 Divider(
                                   color: Colors.grey.shade600,
                                 ),
                                 Text(
                                   plans[index].planDate,
                                   style: TextStyle(
                                       color: Colors.white,
                                       fontWeight:
                                           FontWeight.bold),
                                 ),
                               ],
                             ),
                           ),
                         ),
            
                         // Second part with a different color
                         Expanded(
                           flex: 2,
                           child: Container(
                             height: 135,
                             padding: EdgeInsets.all(10),
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.only(
                                 topRight: Radius.circular(10),
                                 bottomRight: Radius.circular(10),
                               ),
                               color: Colors.white,
                             ),
                             // Light Grey Background
                             child: Column(
                               crossAxisAlignment:
                                   CrossAxisAlignment.start,
                               children: [
                                 Text(
                                   "Type: ${plans[index].type}",
                                   style: TextStyle(
                                     color: cblueColor,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                                 Divider(
                                   color: Colors.grey.shade400,
                                 ),
                                 Text(
                                   "Area: ${plans[index].areaName}",
                                   style: TextStyle(
                                     color: cblueColor,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                                 Divider(
                                   color: Colors.grey.shade400,
                                 ),
                                 Text(
                                   "Remark: ${plans[index].remark}",
                                   style: TextStyle(
                                     color: cblueColor,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                               ],
                             ),
                           ),
                         ),
                       ],
                     ));
               }
            ),
          ) ]));
        
  }
}
 
//                             });
//                       });
//                 })
//           ])
//         ]));
//   }
// }

ValueNotifier<List<MonthModel>> monthList = ValueNotifier([]);
ValueNotifier<int?> selectedMonth = ValueNotifier(null);

Widget _selectMonthWidget() {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: SizedBox(
      width: 155,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: cblueColor),
              hGap(5),
              Text('Select Month'),
            ],
          ),
          vGap(10),
          ValueListenableBuilder<int?>(
            valueListenable: selectedMonth, // Ensure it's an int?
            builder: (context, value, child) {
              return CDropdownButton(
                borderRadius: BorderRadius.circular(8),
                value: value?.toString(), // Convert int? to String?
                onChanged: (Object? v) {
                  // Accept Object? and cast it
                  if (v is String) {
                    // Ensure it's a String before parsing
                    selectedMonth.value = int.tryParse(v);
                    print(v);
                  }
                },
                items: monthList.value.map((month) {
                  return DropdownMenuItem(
                    value: month.mId.toString(), // Convert int to String
                    child: Text(
                      month.month, // Display month name
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                  );
                }).toList(),
                hint: Text(''),
                // Show selected value
              );
            },
          ),
        ],
      ),
    ),
  );
}


ValueNotifier<List<YearModel>> yearsList = ValueNotifier([]);
ValueNotifier<int?> _selectedYear = ValueNotifier(null);


Widget _selectYearWidget() {
  return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: 155,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, color: cblueColor),
                  hGap(5),
                  Text('Select Year')
                ],
              ),
              vGap(5),
              ValueListenableBuilder(
                valueListenable: _selectedYear,
                builder: (context, value, child) {
                  return CDropdownButton(
                borderRadius: BorderRadius.circular(8),
                value: value?.toString(), // Convert int? to String?
                onChanged: (Object? v) {
                  // Accept Object? and cast it
                  if (v is String) {
                    // Ensure it's a String before parsing
                    _selectedYear.value = int.tryParse(v);
                    print(v);
                  }
                },
                items: yearsList.value.map((year) {
                  return DropdownMenuItem(
                    value: year.yId.toString(), // Convert int to String
                    child: Text(
                      year.year, // Display month name
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                  );
                })
                        .toList(),
                    hintText: Text(
                      'Select Year',
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                    hint: Text(''),
                  );
                },
              ),
            ]),
      ));
}

class Plan {
  final int planId;
  final String type;
  final String areaName;
  final String name;
  final String year;
  final String month;
  final String day;
  final String remark;
  final String planDate;

  Plan({
    required this.planId,
    required this.type,
    required this.areaName,
    required this.name,
    required this.year,
    required this.month,
    required this.day,
    required this.remark,
    required this.planDate,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      planId: json['planId'],
      type: json['type'],
      areaName: json['areaname'],
      name: json['Name'],
      year: json['year'],
      month: json['month'],
      day: json['day'],
      remark: json['remark'],
      planDate: json['Plandate'],
    );
  }
}

class MonthModel {
  final String month;
  final int mId;

  MonthModel({required this.month, required this.mId});

  factory MonthModel.fromJson(Map<String, dynamic> json) {
    return MonthModel(
      month: json['Month'],
      mId: json['MId'],
    );
  }
}



class YearModel {
  final String year;
  final int yId;

  YearModel({required this.year, required this.yId});

  factory YearModel.fromJson(Map<String, dynamic> json) {
    return YearModel(
      year: json['Year'],
      yId: json['YId'],
    );
  }
}
