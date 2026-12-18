import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../components/cDropDown.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/res/get_month_res.dart';
import '../../modals/res/get_year_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';
import 'add_plan.dart';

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
   final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final TextEditingController _dateController = TextEditingController();


  bool noDataAvailable = false; // Add this flag at the top of your widget

  @override
  void initState() {
    super.initState();
  
    getTypeListApi();
    getYearListApi();
    getMonthListApi();
  }


  getEditPlanRequest(String planID) async {
    try {
      EasyLoading.show();


      final payload = {

        "planId": planID ?? "",
        "RId": RId ?? "",
        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.EDIT_PLAN_REQUEST,
        data: payload,
      );

      print("getCompletePaln${doctorResponse.data['result']}");
      print("getCompletePaln--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {

        showSuccessMessage(context, "Edit Request Send Successfully");
        loadData();


      }
      EasyLoading.dismiss();
    } catch (e) {
      EasyLoading.dismiss();
      print("getCompletePaln$e");
    }
  }




// Function to fetch months from API
  GetYearRes? _yearlistRes; // Corrected type
  Future<void> getYearListApi() async {
    _isLoading.value = true;
    try {
      Response yearResponse = await Dio().post(Endpoints.GET_YEAR_LISTS);
      final yearResult = GetYearRes.fromJson(yearResponse.data);
      setState(() {
        _yearlistRes = yearResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error occurred while fetching years!");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<List<Plan>> fetchPlans(var selectedTypeId,var selectedMonthId,var selectedYearId) async {
    final response = await http.post(
      Uri.parse(Endpoints.GET_ALL_PLAN_LISTS),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'Rid': RId,
        'month': selectedMonthId.toString(),
        'type': selectedTypeId.toString(),
        'year': selectedYearId.toString(),
        'companyId': companyID,
      },
    );

    print("Response Status Code: ${response.body}");
    print("Response Status Code: ${selectedMonthId.toString()}");
    print("Response Status Code: ${selectedTypeId.toString()}");
    print("Response Status Code: ${selectedYearId.toString()}");
    print("Response Status Code: ${response.statusCode}");
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['result'] == true) {
        List<dynamic> plansJson = data['Data'];
        // Update the list with fetched data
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
                hint: Text('Select Type'),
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
      final typePayload = {"companyId": companyID };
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



  GetMonthRes? _monthlistRes; // Corrected type
  Future<void> getMonthListApi() async {
    _isLoading.value = true;
    try {
      Response monthResponse = await Dio().post(Endpoints.GET_MONTHS_LISTS);
      final monthResult = GetMonthRes.fromJson(monthResponse.data);
      setState(() {
        _monthlistRes = monthResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error occurred while fetching months!");
    } finally {
      _isLoading.value = false;
    }
  }

  loadData()
  async {
    var selectedTypeId = _selectOrg.value?.type;
    var selectedMonthId = selectmonth.value?.MId;
    var selectedYearId = selectyear.value?.YId;

    if (selectedTypeId == null || selectedMonthId == null || selectedYearId == null) {
      // If any value is null, show "No data available"
      setState(() {
        plans = []; // Clear previous data
        noDataAvailable = true; // Set flag to show no data message
      });
      return;
    }

    try {
      List<Plan> fetchedPlans = await fetchPlans(selectedTypeId, selectedMonthId, selectedYearId);
      setState(() {
        plans = fetchedPlans;
        noDataAvailable = fetchedPlans.isEmpty; // If fetchedPlans is empty, show "No data available"
        getMonthListApi();
        getYearListApi();
      });
    } catch (e) {
      print("Error fetching data: $e");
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
// Add this flag at the top of your widget

  onPressed: () async {

              loadData();
},
    
     child:
             Text(
              "     Submit     ",
              style: TextStyle(
                  color: cblueColor, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          SizedBox(
            height: 10,
          ),
         Expanded(


            child: noDataAvailable
      ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(Icons.cancel_presentation_outlined, color: cRedColor, size: 50),
            SizedBox(height: 10),
            Text('No data available\n'  'select all option', style: TextStyle(fontSize: 16, color: cRedColor)),
          ],
        )
      : 
          
           ListView.builder(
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
                                CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.white,
                                    child: Text(
                                      plans[index].name[0],
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24),
                                    ),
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
                                CrossAxisAlignment.center,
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
                                  Visibility(
                                    visible: plans[index].IsCompleted==0,
                                    child: InkWell(
                                      onTap: (){


                                        log("IsApproved>>>>>>>>>>>${plans[index].IsApproved}");
                                        log("EditRequest>>>>>>>>>>>${plans[index].EditRequest}");
                                        if((plans[index].IsApproved==0&&plans[index].EditRequest==0))
                                        {
                                            getEditPlanRequest(plans[index].planId.toString());
                                        }
                                        else if((plans[index].IsApproved==1&&plans[index].EditRequest==1))
                                          {
                                              Navigator.push(context, MaterialPageRoute(builder: (context)=>AddPlanScreen(plan: plans[index],))).then((value){
                                                 loadData();
                                              });

                                          }

                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 3,vertical: 3),
                                        margin: EdgeInsets.symmetric(horizontal: 5),
                                        decoration: BoxDecoration(
                                            color: Colors.blue,
                                            borderRadius: BorderRadius.all(Radius.circular(5.0))
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text( (plans[index].IsApproved==0&&plans[index].EditRequest==0)?"Edit Request":

                                            "Edit",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),),

                                          ],
                                        ),
                                      ),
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


  final ValueNotifier<yearListData?> selectyear = ValueNotifier(null);

  Widget _selectYearWidget() {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ValueListenableBuilder(
        valueListenable: selectyear,
        builder: (context, value, child) {
          return SizedBox(
            width: (getWidth(context) / 2.2),
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(5),
              // Show selected 'Year' instead of 'YId'
              value: selectyear.value?.Year ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final selectedValue = _yearlistRes?.data!
                    .firstWhere((element) => element.YId == v, orElse: () => yearListData());
                selectyear.value = selectedValue!;
                if (selectedValue.YId != 0) {
                  selectyear.value = selectedValue;
                }
              },
              items: _yearlistRes?.data!
                  .map((e) => DropdownMenuItem(
                value: e.YId ?? "", // Use YId as value but show Year
                child: Text(
                  e.Year ?? "", // Display Year
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ),
              ))
                  .toList(),
              hintText: Text(
                'Select Year',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
              hint: Text(''),
            ),
          );
        },
      ),
    );
  }



   InputDecoration _inputDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      suffixIcon: Icon(Icons.calendar_today),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(width: 1, color: cRedColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: cTextfeildBdrColor, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: cTextfeildBdrColor, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }



  final ValueNotifier<monthListData?> selectmonth = ValueNotifier(null);
  Widget _selectMonthWidget() {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: ValueListenableBuilder(
        valueListenable: selectmonth,
        builder: (context, value, child) {
          return SizedBox(
            width: (getWidth(context) / 2.2),
            child: CDropdownButton(
              
             
              
              borderRadius: BorderRadius.circular(5),
              // Show selected 'Year' instead of 'YId'
              value: selectmonth.value?.Month ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final selectedValue = _monthlistRes?.data!
                    .firstWhere((element) => element.MId == v, orElse: () => monthListData());
                selectmonth.value = selectedValue!;
                if (selectedValue.MId != 0) {
                  selectmonth.value = selectedValue;
                }
              },
              items: _monthlistRes?.data!
                  .map((e) => DropdownMenuItem(
                value: e.MId ?? "", // Use YId as value but show Year
                child: Text(
                  e.Month ?? "", // Display Year
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ),
              ))
                  .toList(),
              hintText: Text(
                'Select Month',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
              hint: Text(
                '',
              ),
            ),
          );
        },
      ),
    );
  }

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
  final int IsCompleted;
  final int EditRequest;
  final int IsApproved;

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
    required this.IsCompleted,
    required this.EditRequest,
    required this.IsApproved,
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
      IsCompleted: json['IsCompleted'] ?? 0,
      EditRequest: json['EditRequest'] ?? 0,
      IsApproved:json['IsApproved'] ?? 0,
    );
  }
}
