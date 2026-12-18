import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:reportingplush/view/rsm_screens/view_plan.dart';
import '../../components/cDropDown.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/area_list_res.dart';
import '../../modals/reporting_res/doctor_list.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/res/get_month_res.dart';
import '../../modals/res/get_year_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import 'package:http/http.dart' as http;

import '../../utils/local_storage_dart';
import '../dash_board_screens/home_screen.dart';

class AddPlanScreen extends StatefulWidget {
  Plan?  plan;
  AddPlanScreen({super.key, required this.plan});
  @override
  _AddPlanScreenState createState() => _AddPlanScreenState();
}

class _AddPlanScreenState extends State<AddPlanScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _remarkController = TextEditingController();
  final String? RId = Preferences.getRId();
  final String? companyID = Preferences.getCompanyID();
  final hQID = Preferences.getHqId();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);

  GetTypeRes? _getTypeRes;
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final TextEditingController _dateController = TextEditingController();
  final ValueNotifier<DoctorData?> _selectChemist = ValueNotifier(null);



  @override
  void initState() {
    super.initState();
   // _addPlanApi();
    getYearListApi();
    getMonthListApi();
    getAreaListApi();
    getTypeListApi();
    _DoDate(context);
       Remark();
       if(widget.plan!=null)
         {

           setData();
         }
      

  }

  setData(){
    EasyLoading.show();
    try {
      Future.delayed(Duration(seconds: 3), () {
        setState(() {
          //   _dateController.text= _dateFormat.format(DateTime.parse(widget.plan!.planDate.toString()));
          _remarkController.text = widget.plan!.remark;

          DateTime parsedDate = DateFormat('M/d/yyyy').parse(widget.plan!.planDate);

          // Format the DateTime object into the desired format
          String formattedDate = _dateFormat.format(parsedDate);
          _dateController.text= formattedDate;

          for (var x in _monthlistRes!.data!) {
            if (x.Month!.toUpperCase() == widget.plan!.month.toUpperCase()) {
              selectmonth.value = x;
            }
          }

          for (var x in _yearlistRes!.data!) {
            if (x.Year!.toUpperCase() == widget.plan!.year.toUpperCase()) {
              selectyear.value = x;
            }
          }


          for (var x in _getTypeRes!.data!) {
            if (x.typeName!.toUpperCase() == widget.plan!.type.toUpperCase()) {
              _selectOrg.value = x;
              for (var x in _listRes!.data!) {
                if (x.area!.toUpperCase() ==
                    widget.plan!.areaName.toUpperCase()) {
                  _selectArea.value = x;
                  Future.delayed(Duration(seconds: 1), () {
                    getDoctorListApi(true);
                  });
                }
              }
            }
          }
        });
      });
      EasyLoading.dismiss();
    }catch(e)
    {
      EasyLoading.dismiss();
    }


  }


 Future<void> _selectDate(BuildContext context) async {
  DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    helpText: "Select Date",
    fieldHintText: "DD-MM-YYYY",
    fieldLabelText: "Enter Date",
  );

  if (pickedDate != null) {
    setState(() {
      _dateController.text = _dateFormat.format(pickedDate);
    });
  }
}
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
      Text("Error fetching years!",style: TextStyle(color: Colors.red));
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
  Text("Error fetching years!", style: TextStyle(color: Colors.red));
  } finally {
  _isLoading.value = false;
  }
}




Future<void> getTypeListApi() async {
    _isLoading.value = true;
    
    try {
      final typePayload = {"companyId": companyID ?? ""};
      Response typeResponse = await Dio().post(
        Endpoints.GET_TYPE,
        data: typePayload,
      );

      final typeResult = GetTypeRes.fromJson(typeResponse.data);
      _isLoading.value = false;
      setState(() {
        _getTypeRes = typeResult;
      });
    } catch (e) {
      _isLoading.value = false;
      Text("Error fetching client types!", style: TextStyle(color: Colors.red));
    }
  }

  AreaListRes? _listRes;
  Future<void>  getAreaListApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();

    try {
      final areaPayload = {"Rid": RId ?? "", "companyId": companyID ?? ""};
      Response areaResponse = await Dio().post(
        Endpoints.AREA_LIST,
        data: areaPayload,
      );
      final areaResult = AreaListRes.fromJson(areaResponse.data);
      _isLoading.value = false;
      setState(() {
        _listRes = areaResult;
      });
    } catch (e) {
      _isLoading.value = true;
      showErrorMessage(context, "Error occured!!!");
    }
  }

  final ValueNotifier<AreaData?> _selectArea = ValueNotifier(null);
  final ValueNotifier<yearListData?> selectyear = ValueNotifier(null);
  final ValueNotifier<monthListData?> selectmonth = ValueNotifier(null);

  DoctorListRes? _doctorListRes;
  getDoctorListApi(bool isDefault) async {
    try {
      final doctorPayload = {
        "Rid": RId ?? "",
        "Type": _selectOrg.value?.type,
        "area": _selectArea.value?.areaId,
        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_CLIENT_MASTER,
        data: doctorPayload,
      );

      print("prit---doctorResponse--->${doctorResponse.data['result']}");
      print("doctorResult--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        final doctorResult = DoctorListRes.fromJson(doctorResponse.data);
        setState(() {
          _doctorListRes = doctorResult;
          if(isDefault)
            {
              for(var x in _doctorListRes!.data!)
              {
                if(x.Name!.toUpperCase()==widget.plan!.name.toUpperCase())
                {
                  _selectChemist.value=x;
                }

              }
            }
        });
      }
    } catch (e) {
      print("doctorResponse$e");
    }
  }

  Widget _selectAreaWidget() {
    return ValueListenableBuilder(
        valueListenable: _selectArea,
        builder: (context, value, child) {
          return SizedBox(
            width: (getWidth(context) / 1.0),
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(5),
              value: _selectArea.value?.area ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final areaValue = _listRes?.data!
                    .where((element) => element.area == v)
                    .toList();
                _selectArea.value = areaValue!.first;
                getDoctorListApi(false);
              },
              items: _listRes?.data!
                  .map((e) => DropdownMenuItem(
                value: e.area ?? "",
                child: Text(
                  e.area ?? "",
                  style:
                  TextStyles.getSubTita12(textColor: cBlackColor),
                ),
              ))
                  .toList(),
              hintText: Text(
                'Select Area',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }

  Widget _selectYearWidget() {
    return ValueListenableBuilder(
      valueListenable: selectyear,
      builder: (context, value, child) {
        return SizedBox(
          width: (getWidth(context) / 1.0),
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
    );
  }


Widget _selectMonthWidget() {
  return ValueListenableBuilder(
    valueListenable: selectmonth,
    builder: (context, value, child) {
      return SizedBox(
        width: getWidth(context) / 1.0,
        child: CDropdownButton(
          borderRadius: BorderRadius.circular(6),
          boaderColor: cTextfeildBdrColor,
           
          // Show selected 'Month' instead of 'MId'
          value: selectmonth.value?.Month ?? "",
          onChanged: (v) async {
            final selectedValue = _monthlistRes?.data!
                .firstWhere((element) => element.MId == v, orElse: () => monthListData());
            selectmonth.value = selectedValue!;
            if (selectedValue.MId != null) {
              selectmonth.value = selectedValue;
              
            }
          },
          items: _monthlistRes?.data!
              .map((e) => DropdownMenuItem(
                    value: e.MId ?? "", // Use MId as value but show Month
                    child: Text(
                      e.Month ?? "", // Display Month
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                  ))
              .toList(),
          hintText: Text(
            'Select Month',
            style: TextStyles.getSubTita12(textColor: cBlackColor),
          ),
          hint: Text(''),
        ),
      );
    },
  );
}

   Widget _selectTypeWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.home_work_outlined, color: Colors.blue.shade600),
            SizedBox(width: 5),
            Text('Client Type', style: TextStyle(fontWeight: FontWeight.bold))
          ],
        ),
        SizedBox(height: 10),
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
                'Client Type',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
              hint: Text(
                '',
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _selectChemistWidget() {

    return
    //   Container(
    //   width: getWidth(context) * 1,
    //
    //   child: DropdownSearch<String>(
    //     selectedItem:_selectChemist.value==null?"Select":_selectChemist.value!.Name??"Select",
    //     items:
    //         (filter, infiniteScrollProps) =>
    //     _doctorListRes != null
    //         ? _doctorListRes!.data!
    //         .map((value) => value.Name)
    //         .where(
    //           (typeName) =>
    //       typeName != null,
    //     )
    //         .cast<String>()
    //         .toList()
    //         : [""],
    //
    //     decoratorProps: DropDownDecoratorProps(
    //       decoration: InputDecoration(
    //         contentPadding: EdgeInsets.all(18),
    //         border: OutlineInputBorder(
    //           borderRadius: BorderRadius.circular(10),
    //           borderSide: BorderSide(
    //             color: Colors.grey,
    //           ),
    //         ),
    //       ),
    //     ),
    //     popupProps: PopupProps.menu(
    //       showSearchBox: true,
    //       searchFieldProps: TextFieldProps(
    //         decoration: InputDecoration(
    //           hintText: "Search position...",
    //           border: OutlineInputBorder(
    //             borderRadius: BorderRadius.circular(10),
    //             borderSide: BorderSide(
    //               color: Colors.grey,
    //             ),
    //           ),
    //         ),
    //       ),
    //     ),
    //     onChanged: (v) {
    //       log(">>>>>>>>>>>${v} ${_doctorListRes!.data!.length}");
    //       log(">>>>>>>>>>>${v} ${_doctorListRes!.data![0].Name}");
    //
    //       final chemistValue =
    //       _doctorListRes?.data!
    //           .where((element) => element.Name == v)
    //           .toList();
    //       log(">>>>>>>>>>>aa ${json.encode(chemistValue!.first)}");
    //       setState(() {
    //         _selectChemist.value = chemistValue!.first;
    //       });
    //     },
    //   ),
    // );
    ValueListenableBuilder(
        valueListenable: _selectChemist,
        builder: (context, value, child) {
          return SizedBox(
            width: (getWidth(context) / 1.0),
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(5),
              value: _selectChemist.value?.Name ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final chemistValue =
                _doctorListRes?.data!
                    .where((element) => element.Name == v)
                    .toList();
                log(">>>>>>>>>>>aa ${json.encode(chemistValue!.first)}");
                setState(() {
                  _selectChemist.value = chemistValue.first;
                });
              },
              items: _doctorListRes?.data
                  ?.map((value) => DropdownMenuItem(
                value: value.Name ?? "",
                child: Text(
                  value.Name ?? "",
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ),
              ))
                  .toList() ??
                  [],

              hintText: Text(
                'Select Client',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(title: Text(widget.plan==null?"Add Plan":"Update Plan")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              children: [
                 _selectTypeWidget(),
                 SizedBox(height: 10,),
                _selectAreaWidget(),
                SizedBox(height: 10,),
                _selectChemistWidget(),

                  SizedBox(height: 10,),
                _selectYearWidget(),
                  SizedBox(height: 10,),
                _selectMonthWidget(),
                  SizedBox(height: 10,),
                _DoDate(context),
                SizedBox(height: 20),
               Remark(),
            
               SizedBox(height: 20), 
             ElevatedButton(style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.blue)),
              onPressed: () {

               if(widget.plan==null)
                 {
                   _submitForm();
                 }
               else
                 {

                  _uPdateForm();
              }},
             
             
              child: Text(
              widget.plan==null?  "Submit" : "Update",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            
             ],
            ),
          ),

        )
      ),
    );
  }


 



Future<List<DailyActivity>> fetchDailyActivities() async {
  final String apiUrl = 'http://raviestaps-002-site18.gtempurl.com/app/dailyactivity/';

  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Rid': RId,
        'currentdate': DateFormat('dd/MM/yyyy').format(DateTime.now()), // Use current date dynamically
        'companyId': companyID,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      print('API Response: $responseData'); // Debugging

      if (responseData.containsKey('Data') && responseData['Data'] is List) {
        final List<dynamic> data = responseData['Data'];
        return data.map((json) => DailyActivity.fromJson(json)).toList();
      } else {
        throw Exception('Unexpected API response format');
      }
    } else {
      throw Exception('Failed to load daily activities: ${response.statusCode}');
    }
  } catch (e) {
    print("Fetch Error: $e");
    return [];
  }
}

Future<void> _submitForm() async {
  if (!_formKey.currentState!.validate()) {
    showErrorMessage(context, "Please fill all required fields!");
    return;
  }

  // Collecting Data
  final selectedYear = selectyear.value?.YId ?? "";
  final selectedMonth = selectmonth.value?.MId ?? "";
  final selectedArea = _selectArea.value?.area ?? "";
  final selectedType = _selectOrg.value?.type ?? "";
  final remark = _remarkController.text.trim();
  final doDate = _dateController.text.trim();

  if (selectedYear.isEmpty || selectedMonth.isEmpty || selectedArea.isEmpty || doDate.isEmpty || remark.isEmpty||selectedType == Null) {
    showErrorMessage(context, "Please select all required fields.");
    return;
  }

  final payload = {
    "Rid": RId ?? '',
    "Aid": _selectArea.value?.areaId ?? "",
    "companyId": companyID ?? '',
    "Cid": _selectChemist.value!.ClientId ?? '',
    "Type": _selectOrg.value?.type,
    "month": selectmonth.value!.MId,
    "Dodate": doDate,
    "year": selectedYear,
    "remark": remark,
  };

  log("payload>>>>>>>>   $payload");

  _isLoading.value = true;
  try {
    Response response = await Dio().post(Endpoints.ADD_PLAN, data: payload);

    if (response.statusCode == 200) {

      log("getCompletePaln${response.data['result']}");
      log("getCompletePaln--->${response.data.toString()}");

      if (response.data['result'] == true) {
        showSuccessMessage(context, response.data['message']);
        fetchDailyActivities();
      }
      else
        {
          showErrorMessage(context, response.data['message']);
        }



      // Refresh activities list after successful submission
      final updatedActivities = await fetchDailyActivities();
      setState(() {
       updatedActivities; // Update UI
      });

      Navigator.pop(context); // Go back to the previous screen
    } else {
      showErrorMessage(context, "Failed to submit plan! Status: ${response.statusCode}");
    }
  } catch (e) {
    showErrorMessage(context, "Error occurred while submitting: $e");
  } finally {
    _isLoading.value = false;
  }
}
Future<void> _uPdateForm() async {
  // if (!_formKey.currentState!.validate()) {
  //   showErrorMessage(context, "Please fill all required fields!");
  //   return;
  // }


  // Collecting Data
  final selectedYear = selectyear.value?.YId ?? "";
  final selectedMonth = selectmonth.value?.MId ?? "";
  final selectedArea = _selectArea.value?.area ?? "";
  final selectedType = _selectOrg.value?.type ?? "";
  final remark = _remarkController.text.trim();
  final doDate = _dateController.text.trim();

  if (selectedYear.isEmpty || selectedMonth.isEmpty || selectedArea.isEmpty || doDate.isEmpty || remark.isEmpty||selectedType == Null) {
    showErrorMessage(context, "Please select all required fields.");
    return;
  }

  final payload = {
    "planId": widget.plan!.planId.toString() ?? '',
    "Rid": RId ?? '',
    "Aid": _selectArea.value?.areaId ?? "",
    "companyId": companyID ?? '',
    "Cid": _selectChemist.value!.ClientId ?? '',
    "Type": _selectOrg.value?.type,
    "month": selectmonth.value!.MId,
    "Dodate": doDate,
    "year": selectedYear,
    "remark": remark,
  };

  log("updatepayload>>>>>>>>   $payload");

  _isLoading.value = true;
  try {
    Response response = await Dio().post(Endpoints.UPDATE_PLAN, data: payload);

    if (response.statusCode == 200) {

      if (response.data['result'] == true) {
        showSuccessMessage(context, response.data['message']);
        fetchDailyActivities();
      }
      else
      {
        showErrorMessage(context, response.data['Data']);
      }

      // Refresh activities list after successful submission
      final updatedActivities = await fetchDailyActivities();
      setState(() {
       updatedActivities; // Update UI
      });

      Navigator.pop(context); // Go back to the previous screen
    } else {
      showErrorMessage(context, "Failed to Update plan! Status: ${response.statusCode}");
    }
  } catch (e) {
    showErrorMessage(context, "Error occurred while Updating: $e");
  } finally {
    _isLoading.value = false;
  }
}


// Function to delete a plan
Future<void> deletePlan(int planId, String companyId) async {
  final String url = "http://raviestaps-002-site18.gtempurl.com/app/deleteplan/";

  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"planId": planId, "companyId": companyId}),
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      if (jsonData['result'] == true) {
        print("Plan deleted successfully: \${jsonData['message']}");
      } else {
        print("Failed to delete plan: \${jsonData['message']}");
      }
    } else {
      print("Error: \${response.statusCode}, \${response.body}");
    }
  } catch (e) {
    print("Exception: \$e");
  }
}  

 



Future<bool?> _confirmDelete(BuildContext context, int planId, int companyId) async {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Delete Plan"),
        content: Text("Are you sure you want to delete this plan?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(true);
              await deletePlan(planId, companyID.toString());
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
}





  TextFormField Remark() {
    return TextFormField(
controller: _remarkController,
maxLines: 5,
enabled: true, // Controls whether the field is editable
decoration: InputDecoration(
  hintText: "Enter Remark",
  counterStyle: TextStyle(color: Colors.white), // Style for character counter
  filled: true, // If you want a filled background
  fillColor: Colors.white, // Background color of the field
  focusColor: Colors.grey.shade300, // Color when the field is focused
  hoverColor: Colors.blue.shade100, // Color when hovering

  // Icon inside the text field (optional)
 // suffixIcon: Icon(Icons.comment, color: Colors.blue.shade600,),

  // Border styles
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(width: 1, color: Colors.black),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color:Colors.grey.shade300, width: 2),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.red, width: 1),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.red, width: 2),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
),
);
  }

  TextFormField _DoDate(BuildContext context) {
    return TextFormField(
controller: _dateController,
enabled: true, // You can change this to false if needed
decoration: InputDecoration(
  labelText: "DoDate",
  counterStyle: TextStyle(color: Colors.white), // Customize counter text style
  suffixIcon: IconButton(
    icon: Icon(Icons.calendar_today, color: Colors.blue.shade600,),
    onPressed: () => _selectDate(context),
  ),
  filled: true, // Set to true if you want a background color
  fillColor: Colors.white, // Background color of the field
  focusColor: Colors.grey.shade300, // Color when focused
  hoverColor: Colors.blue.shade100, // Color when hovered

  // Border styles
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(width: 1, color: Colors.black),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.red, width: 1),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.red, width: 2),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
),
);
  }

/*
  Future<void> _addPlanApi() async {
    _isLoading.value = true;
    try {
      final payload = {
        "Rid": RId ?? '',
        "Aid": _selectArea.value?.areaId ?? "",
        "companyId":companyID ?? '',
        "Did": hQID,
        "Type": _selectOrg.value?.type,
        "month": selectmonth.value!.MId,
        "Dodate": _dateController.text.trim(),
        "year": selectyear.value!.YId,
        "remark": _remarkController.text.trim(),
      };
      print("payload:::::::::::::::::$payload");
      Response response = await Dio().post(
        Endpoints.ADD_PLAN,
        data: payload,
      );
      final result = json.decode(response.toString());
      if (result["result"] == true) {
       Text("Plan added successfully!", style: TextStyle(color: Colors.green));
      } else {
        Text(result["message"] ?? "Failed to add plan!", style: TextStyle(color: Colors.red));
      }
    } catch (e) {
      Text("Error adding plan: $e", style: TextStyle(color: Colors.red));
    } finally {
      _isLoading.value = false;
    }
  }*/

}
