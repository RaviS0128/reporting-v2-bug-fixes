import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:reportingplush/ApiProvider/api_provider.dart';
import 'package:sizer/sizer.dart';
import '../../../components/cButton.dart';
import '../../../constants/cColors.dart';
import '../../../resourses/text_styles.dart';
import '../../../utils/display_utils.dart';
import '../../components/cDropDown.dart';
import '../../modals/ReportModel/AllEmplopyees.dart';
import '../../modals/ReportModel/reportresponse.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../utils/local_storage_dart';
import '../ViewProductScreen/ViewProductScreen.dart';
import '../dash_board_screens/leaves_histry_list_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int switchScreem = 0;
  // KycAbhaCardScreen

  @override
  void initState() {
    setState(() {
      switchScreem = switchScreem;
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: cblueColor,
        appBar: AppBar(
          backgroundColor: cblueColor,
          title: Text(
            "Report",
            style: TextStyles.getSubTital20(textColor: cWhiteColor),
          ),
          leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.navigate_before,
              color: cWhiteColor,
              size: 40,
            ),
          ),
        ),
        body: Container(
          height: getHeight(context),
          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          margin: EdgeInsets.symmetric(vertical: 30),
          decoration: BoxDecoration(
              color: cWhiteColor,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30))),
          child: Column(
            children: [
              vGap(20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 1),
                child: TabBar(
                    labelPadding: EdgeInsets.symmetric(horizontal: 4),
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: cWhiteColor,
                    unselectedLabelColor: cBlackColor,
                    labelColor: cWhiteColor,
                    indicator: BoxDecoration(
                        color: cblueColor,
                        borderRadius: BorderRadius.circular(10.0)),
                    tabs: [
                      Tab(
                        child: Container(
                          width: 40.w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: cBlackColor.withOpacity(0.10),
                                blurRadius: 0,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Align(
                            alignment: Alignment.center,
                            child: Text("Employe Report",
                                style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ),
                      Tab(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: cBlackColor.withOpacity(0.10),
                                blurRadius: 0,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Align(
                            alignment: Alignment.center,
                            child: Text("Self Report",
                                style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ),
                    ]),
              ),
              Expanded(
                child: TabBarView(
                  controller: null,
                  children: [
                    EmployeReportTab(),
                    SelfReportTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmployeReportTab extends StatefulWidget {
  const EmployeReportTab({super.key});

  @override
  _EmployeReportTabState createState() => _EmployeReportTabState();
}

class _EmployeReportTabState extends State<EmployeReportTab> {
  final _formKey = GlobalKey<FormState>();

  // TextEditingControllers for the text fields
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final companyID = Preferences.getCompanyID();
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);
  late final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  // Format for the date
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final String _selectedOption = "";

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

  
  if (selectedDate != null) {
    // Set the selected date in the controller
     controller.text = _dateFormat.format(selectedDate);
  }
      }



  GetTypeRes? _getTypeRes;
  Future<void> getTypeListApi() async {
    _isLoading.value = true;
    try {
      final typePayload = {"companyId": companyID ?? ""};
      var typeResponse = await Dio().post(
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
      showErrorMessage(context, "Error fetching client types!");
    }
  }



  @override
  void initState() {
    getTypeListApi();
    loadAllEmployee();
    super.initState();
  }
  List<Employess> listEmployee=[];
  Employess? _selectedEmployee;

  loadAllEmployee() async {
     await  ApiProvider().getAllEomplyee(context).then((value){


       if(value!=null)
         {
           if(value.statusCode==200)
             {
               AllEmployeeResponse empresponse =  AllEmployeeResponse.fromJson(value.data);
               listEmployee = empresponse.data;
               print("loadAllEmployee  >>>>>> ${empresponse.data}");
             }


         }


    });
  }

  List<EmployeeReport>  employeRecorList =[];
  Future<void> getReportApi() async {

    // var data = {
    //         'RId': RId,
    //         'fromdate': '25/03/2025',
    //         'todate': '29/03/2025',
    //         'companyId': companyID,
    //         'Type': '1'
    //       };

    _isLoading.value = true;
    try {
      var data = {
        'RId': _selectedEmployee!.rid.toString(),
        'fromdate': _fromDateController.text,
        'todate': _toDateController.text,
        'companyId': companyID,
        'Type': _selectOrg.value!.type.toString()
      };


      var typeResponse = await Dio().post(
        Endpoints.GET_EMPREPORT,
        data: data,
      );

      print("GET_EMPREPORT>>>>>>>>>>${typeResponse.statusCode}");
      print("GET_EMPREPORT>>>>>>>>>>${typeResponse.data}");

      if(typeResponse.statusCode==200) {



        final responseData = jsonDecode(json.encode(typeResponse.data));

        if (responseData is Map<String, dynamic> && responseData.containsKey('result')) {
          bool resultValue = responseData['result'] as bool;
          print('Result value: $resultValue');

          if(resultValue)
          {
            EmployeeRecordResponse empresponse = EmployeeRecordResponse.fromJson(
                typeResponse.data);
            _isLoading.value  = false;
            setState(() {
              employeRecorList = empresponse.data;
            });
          }
          else
          {
            setState(() {
              _isLoading.value  = false;
            });
            if(responseData.containsKey('Data'))
            {
              showErrorMessage(context, responseData['Data']);
            }
            else if(responseData.containsKey('responseData'))
            {
              showErrorMessage(context, responseData['responseData']);
            }

          }



        } else {
          setState(() {
            _isLoading.value  = false;
          });
          print('Unexpected JSON structure: $responseData');
        }








      }
    } catch (e) {
      _isLoading.value = false;
      showErrorMessage(context, "Error fetching reports ");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                children: [
                  _fromDatePicker(context),
                  hGap(10),
                  _toDatePicker(context),
                ],
              ),
              vGap(10),
              SizedBox(
                width: getWidth(context) * 1,

                child: DropdownSearch<String>(
                  selectedItem: _selectOrg.value?.typeName ?? "Select Client",
                  items:
                      (filter, infiniteScrollProps) =>
                  _getTypeRes != null
                      ? _getTypeRes!.data!
                      .map((value) => value.typeName)
                      .where(
                        (typeName) =>
                    typeName != null,
                  )
                      .cast<String>()
                      .toList()
                      : [],

                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  popupProps: PopupProps.menu(
                    showSearchBox: true,
                    searchFieldProps: TextFieldProps(
                      decoration: InputDecoration(
                        hintText: "Search ...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    var selectedType = _getTypeRes?.data
                        ?.firstWhere(
                          (e) => e.typeName == v,
                      orElse:
                          () => typeListData(
                        typeName: "",
                        type: 0,
                      ),
                    );

                    if (selectedType?.type != 0) {
                      _selectOrg.value = selectedType;

                      print(selectedType!.toJson().toString());
                      setState(() {
                        Preferences.setType(
                          _selectOrg.value?.type?.toString() ??
                              "",
                        );
                      });
                    }
                  },
                ),
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.start,
              //   children: [
              //     Radio<String>(
              //       value: "chemist",
              //       groupValue: _selectedOption,
              //       onChanged: (value) {
              //         setState(() {
              //           _selectedOption = value!;
              //         });
              //       },
              //     ),
              //     Text("Chemist"),
              //     Radio<String>(
              //       value: "doctor",
              //       groupValue: _selectedOption,
              //       onChanged: (value) {
              //         setState(() {
              //           _selectedOption = value!;
              //         });
              //       },
              //     ),
              //     Text("Doctor"),
              //   ],
              // ),
              // To Date

              vGap(20),

              SizedBox(
                width: getWidth(context) * 1,

                child: DropdownSearch<String>(
                  selectedItem:_selectedEmployee==null?"Select Employee": _selectedEmployee!.empName ?? "Select Employee",
                  items:
                      (filter, infiniteScrollProps) =>
                  listEmployee
                      .map((value) => value.empName)
                      .where(
                        (name) =>
                        name != null,
                  )
                      .cast<String>()
                      .toList(),

                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  popupProps: PopupProps.menu(
                    showSearchBox: true,
                    searchFieldProps: TextFieldProps(
                      decoration: InputDecoration(
                        hintText: "Search ...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    var selectedEmployee = listEmployee.firstWhere(
                          (e) => e.empName == v,
                      orElse:
                          () => Employess(empName: '', rid: 0
                       
                      ),
                    );

                       _selectedEmployee=selectedEmployee;
                       setState(() {

                       });
                     
                  },
                ),
              ),
              vGap(20),
              CButton(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 30,
                  ),
                  color: cblueColor,
                  borderRadius: 10.0,
                  onPressed: () {

                    getReportApi();
                  },
                  text: Text(
                    "VIEW REPORT",
                    style: TextStyles.getSubTita16(textColor: cWhiteColor),
                  )),

              _isLoading==true?CircularProgressIndicator():
              Expanded(
                child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: employeRecorList.length,
                    itemBuilder: (context,index){

                      EmployeeReport model =  employeRecorList[index];

                      return  Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Card(
                          elevation: 4,
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined),
                                    hGap(5),
                                    Text("Area Name: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.areaname),
                                  ],
                                ),

                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.person),
                                    hGap(5),
                                    Text("Name: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.name),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.person),
                                    hGap(5),
                                    Text("Client Type: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.clientType),
                                  ],
                                ),
                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.location_city),
                                    hGap(5),
                                    Text("Organization: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.organization),
                                  ],
                                ),

                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.calendar_month),
                                    hGap(5),
                                    Text("Report Date: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.reportdate),
                                  ],
                                ),

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.people),
                                    hGap(5),
                                    Text("With Whom: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.withwhom),
                                  ],
                                ),

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.note_alt_outlined),
                                    hGap(5),
                                    Text("Remarks: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.remark),
                                  ],
                                ),

                                SizedBox(height: 8),
                                CButton(
                                  width: double.infinity,
                                  text: Text("View Product",style:TextStyle(color: Colors.white)),
                                  onPressed: (){
                                    // if(model.productreports==null||model.productreports!.length==0)
                                    // {
                                    //   showErrorMessage(context, "Product Not Available");
                                    // }

                                      Navigator.push(context, MaterialPageRoute(builder: (context)=>Viewproductscreen(productreports: model.productreports, giftreports: model.giftreports, samplereports: model.samplereports,)));

                                  },
                                )



                              ],
                            ),
                          ),
                        ),
                      );


                    }),
              )
            ],
          ),
        ),
      ),
    );
  }

  Flexible _fromDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _fromDateController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'From Date',
          hintText: 'From Date',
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
        ),
        onTap: () => _selectDate(context, _fromDateController),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a from date';
          }
          return null;
        },
      ),
    );
  }

  Flexible _toDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _toDateController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'To Date',
          hintText: 'Select To Date',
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
        ),
        onTap: () => _selectDate(context, _toDateController),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a to date';
          }
          return null;
        },
      ),
    );
  }

  Widget _selectMonthWidget() {
    String selectedMonth = "Select"; // Replace with your static default month

    return SizedBox(
      width: (getWidth(context)),
      child: CDropdownButton(
        borderRadius: BorderRadius.circular(5),
        value: selectedMonth,
        boaderColor: cTextfeildBdrColor,
        onChanged: (v) async {
          final monthValue =
              months.where((element) => element.name == v).toList();
          if (monthValue.isNotEmpty) {
            selectedMonth =
                monthValue.first.name ?? "January"; // Change static value
          }
        },
        items: months
            .map((e) => DropdownMenuItem(
                  value: e.name ?? "",
                  child: Text(
                    e.name ?? "",
                    style: TextStyles.getSubTita12(textColor: cBlackColor),
                  ),
                ))
            .toList(),
        hintText: Text(
          selectedMonth,
          style: TextStyles.getSubTita12(textColor: cBlackColor),
        ), hint: Text(''), 
      ),
    );
  }
}

class SelfReportTab extends StatefulWidget {
  const SelfReportTab({super.key});

  @override
  _SelfReportTabState createState() => _SelfReportTabState();
}

class _SelfReportTabState extends State<SelfReportTab> {
  final _formKey = GlobalKey<FormState>();

  // TextEditingControllers for the text fields
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final type = Preferences.getType();
  // Format for the date
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final String _selectedOption = "";

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

   if (selectedDate != null) {
    // Set the selected date in the controller
     controller.text = _dateFormat.format(selectedDate);
  }
      }
  List<EmployeeReport>  employeRecorList =[];
 bool  _isLoading = false;
  Future<void> getReportApi() async {
    print("Report Self Type $type");
    setState(() {
      employeRecorList.clear();
    });
    // var data = {
    //         'RId': RId,
    //         'fromdate': '25/03/2025',
    //         'todate': '29/03/2025',
    //         'companyId': companyID,
    //         'Type': '1'
    //       };

    _isLoading = true;
    try {
      var data = {
        'RId': RId,
        'fromdate': _fromDateController.text,
        'todate': _toDateController.text,
        'companyId': companyID,
        'Type': _selectOrg.value!.type.toString()
      };


      var typeResponse = await Dio().post(
        Endpoints.GET_EMPREPORT,
        data: data,
      );

      print("GET_EMPREPORT>>>>>>>>>>$data");
      print("GET_EMPREPORT>>>>>>>>>>${typeResponse.statusCode}");
      print("GET_EMPREPORT>>>>>>>>>>${typeResponse.data}");

      if(typeResponse.statusCode==200) {



        final responseData = jsonDecode(json.encode(typeResponse.data));

        if (responseData is Map<String, dynamic> && responseData.containsKey('result')) {
          bool resultValue = responseData['result'] as bool;
          print('Result value: $resultValue');

          if(resultValue)
          {
            EmployeeRecordResponse empresponse = EmployeeRecordResponse.fromJson(
                typeResponse.data);
            _isLoading = false;
            setState(() {
              employeRecorList = empresponse.data;
            });
          }
          else
          {
            setState(() {
              _isLoading = false;
            });
            if(responseData.containsKey('Data'))
              {
                showErrorMessage(context, responseData['Data']);
              }
            else if(responseData.containsKey('responseData'))
              {
                showErrorMessage(context, responseData['responseData']);
              }

          }



        } else {
          setState(() {
            _isLoading = false;
          });
          print('Unexpected JSON structure: $responseData');
        }








      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      showErrorMessage(context, "Error fetching reports!");
    }
  }
  GetTypeRes? _getTypeRes;
  Future<void> getTypeListApi() async {
    try {
      final typePayload = {"companyId": companyID ?? ""};
      var typeResponse = await Dio().post(
        Endpoints.GET_TYPE,
        data: typePayload,
      );

      final typeResult = GetTypeRes.fromJson(typeResponse.data);
      setState(() {
        _getTypeRes = typeResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error fetching client types!");
    }
  }
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);

  @override
  void initState() {
    getTypeListApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                children: [
                  _fromDatePicker(context),
                  hGap(10),
                  _toDatePicker(context),
                ],
              ),
              vGap(20),
              SizedBox(
                width: getWidth(context) * 1,

                child: DropdownSearch<String>(
                  selectedItem: _selectOrg.value?.typeName ?? "Select Client",
                  items:
                      (filter, infiniteScrollProps) =>
                  _getTypeRes != null
                      ? _getTypeRes!.data!
                      .map((value) => value.typeName)
                      .where(
                        (typeName) =>
                    typeName != null,
                  )
                      .cast<String>()
                      .toList()
                      : [],

                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  popupProps: PopupProps.menu(
                    showSearchBox: true,
                    searchFieldProps: TextFieldProps(
                      decoration: InputDecoration(
                        hintText: "Search ...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    var selectedType = _getTypeRes?.data
                        ?.firstWhere(
                          (e) => e.typeName == v,
                      orElse:
                          () => typeListData(
                        typeName: "",
                        type: 0,
                      ),
                    );

                    if (selectedType?.type != 0) {
                      _selectOrg.value = selectedType;

                      print(selectedType!.toJson().toString());
                      setState(() {
                        Preferences.setType(
                          _selectOrg.value?.type?.toString() ??
                              "",
                        );
                      });
                    }
                  },
                ),
              ),
              vGap(20),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.start,
              //   children: [
              //     Radio<String>(
              //       value: "chemist",
              //       groupValue: _selectedOption,
              //       onChanged: (value) {
              //         setState(() {
              //           _selectedOption = value!;
              //         });
              //       },
              //     ),
              //     Text("Chemist"),
              //     Radio<String>(
              //       value: "doctor",
              //       groupValue: _selectedOption,
              //       onChanged: (value) {
              //         setState(() {
              //           _selectedOption = value!;
              //         });
              //       },
              //     ),
              //     Text("Doctor"),
              //   ],
              // ),
              // To Date

              // Submit Button
              CButton(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 30,
                  ),
                  color: cblueColor,
                  borderRadius: 10.0,
                  onPressed: () {

                    getReportApi();
                  },
                  text: Text(
                    "VIEW REPORT",
                    style: TextStyles.getSubTita16(textColor: cWhiteColor),
                  )),
              vGap(20),
              _isLoading==true?CircularProgressIndicator():
              Expanded(
                child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: employeRecorList.length,
                    itemBuilder: (context,index){

                      EmployeeReport model =  employeRecorList[index];

                      return  Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Card(
                          elevation: 4,
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined),
                                    hGap(5),
                                    Text("Area Name: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.areaname),
                                  ],
                                ),

                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.person),
                                    hGap(5),
                                    Text("Name: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.name),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.person),
                                    hGap(5),
                                    Text("Client Type: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.clientType),
                                  ],
                                ),
                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.location_city),
                                    hGap(5),
                                    Text("Organization: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.organization),
                                  ],
                                ),

                                SizedBox(height: 8),

                                Row(
                                  children: [
                                    Icon(Icons.calendar_month),
                                    hGap(5),
                                    Text("Report Date: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.reportdate),
                                  ],
                                ),

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.people),
                                    hGap(5),
                                    Text("With Whom: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.withwhom),
                                  ],
                                ),

                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.note_alt_outlined),
                                    hGap(5),
                                    Text("Remarks: ",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                                    Text(model.remark),
                                  ],
                                ),

                                SizedBox(height: 8),
                                CButton(
                                  width: double.infinity,
                                  text: Text("View Product",style:TextStyle(color: Colors.white)),
                                onPressed: (){

                                    print(">>>>>>>>>>>>${model.productreports}");
                                  //
                                  // if(model.productreports==null||model.productreports!.length==0)
                                  //   {
                                  //     showErrorMessage(context, "Product Not Available");
                                  //   }
                                  // else
                                  //   {
                                      Navigator.push(context, MaterialPageRoute(builder: (context)=>Viewproductscreen(productreports: model.productreports, giftreports: model.giftreports, samplereports: model.samplereports,)));
                                    // }
                                },
                                )



                              ],
                            ),
                          ),
                        ),
                      );


                }),
              )


            ],
          ),
        ),
      ),
    );
  }

  Flexible _fromDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _fromDateController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'From Date',
          hintText: 'From Date',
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
        ),
        onTap: () => _selectDate(context, _fromDateController),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a from date';
          }
          return null;
        },
      ),
    );
  }

  Flexible _toDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _toDateController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'To Date',
          hintText: 'Select To Date',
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
        ),
        onTap: () => _selectDate(context, _toDateController),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a to date';
          }
          return null;
        },
      ),
    );
  }

  Widget _selectMonthWidget() {
    String selectedMonth = "Select"; // Replace with your static default month

    return SizedBox(
      width: (getWidth(context)),
      child: CDropdownButton(
        borderRadius: BorderRadius.circular(5),
        value: selectedMonth,
        boaderColor: cTextfeildBdrColor,
        onChanged: (v) async {
          final monthValue =
              months.where((element) => element.name == v).toList();
          if (monthValue.isNotEmpty) {
            selectedMonth =
                monthValue.first.name ?? "January"; // Change static value
          }
        },
        items: months
            .map((e) => DropdownMenuItem(
                  value: e.name ?? "",
                  child: Text(
                    e.name ?? "",
                    style: TextStyles.getSubTita12(textColor: cBlackColor),
                  ),
                ))
            .toList(),
        hintText: Text(
          selectedMonth,
          style: TextStyles.getSubTita12(textColor: cBlackColor),
        ), hint:Text(''),
      ),
    );
  }
}
