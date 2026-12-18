import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';
import '../../components/cButton.dart';
import '../../constants/cColors.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/reporting_res/missed_doctor_report_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class MissedReportsScreen extends StatefulWidget {
  const MissedReportsScreen({super.key});

  @override
  _MissedReportsScreenState createState() => _MissedReportsScreenState();
}

class _MissedReportsScreenState extends State<MissedReportsScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  String _selectedOption = "";
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);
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
  bool isloading =false;

  // @override
  // void initState() {
  //
  //   super.initState();
  // }
  @override
  void initState() {
    super.initState();
    getTypeListApi();
    // dataFromMissedDoctorReportApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cblueColor,
      appBar: AppBar(
        backgroundColor: cblueColor,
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
        title: Text(
          'Missed Repords',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
      ),
      body: Container(
        height: getHeight(context),
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
            color: cWhiteColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30), topRight: Radius.circular(30))),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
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
                    selectedItem: _selectOrg.value?.typeName ?? "Select",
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

            //    _deparmentOption(),
                vGap(20),
                CButton(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 30,
                    ),
                    color: cblueColor,
                    borderRadius: 10.0,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();


                        print("OrgyType__${_selectOrg.value}");
                        if(_selectOrg.value==null)
                          {
                            showErrorMessage(context,"Please select Org Type");
                          }
                          else
                            {
                              dataFromMissedDoctorReportApi();
                            }



                        // if (_selectedOption == 'doctor') {
                        //   await dataFromMissedDoctorReportApi();
                        // } else if (_selectedOption == 'chemist') {
                        //   await dataFromMissedChemistReportApi();
                        // }
                      }
                      else
                        {
                          print("OrgyType_else_$_selectOrg");
                        }
                    },
                    text: Text(
                      "VEIW REPORT",
                      style: TextStyles.getSubTita16(textColor: cWhiteColor),
                    )),
                vGap(20),
               isloading == true
                    ? CircularProgressIndicator(
                        color: cblueColor,
                      )
                    : (_missedDoctorReportRes == null ||
                            _missedDoctorReportRes!.data!.isEmpty)
                        ? Image.asset(ImageConstants.noDataFoundPng)
                        : Expanded(
                            child: ListView.builder(
                              itemCount:
                                  _missedDoctorReportRes?.data?.length ?? 0,
                              shrinkWrap: true,
                              primary: false,
                              itemBuilder: (context, index) {
                                final listData =
                                    _missedDoctorReportRes?.data?[index];
                                return Container(
                                  margin: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 20),
                                  decoration: BoxDecoration(
                                      color: cWhiteColor,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                            color: cGrayColor,
                                            blurRadius: 3,
                                            spreadRadius: 1,
                                            offset: Offset(1, 0))
                                      ]),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Name :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.Name ?? "",
                                            style: TextStyles.getSubTita15(
                                                textColor: cBlackColor),
                                          ),
                                        ],
                                      ),
                                      vGap(4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Organization Name :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.Organization ?? "",
                                            style: TextStyles.getSubTita15(
                                                textColor: cBlackColor),
                                          ),
                                        ],
                                      ),
                                      vGap(4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Mobile :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.mobileNo ?? "",
                                            style: TextStyles.getSubTita15(
                                                textColor: cBlackColor),
                                          ),
                                        ],
                                      ),
                                      vGap(4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Address :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Flexible(
                                            flex: 1,
                                            child: Text(
                                              listData?.address ?? "",
                                              maxLines: 4,
                                              style: TextStyles.getSubTita15(
                                                  textColor: cBlackColor),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                // To Date
              ],
            ),
          ),
        ),
      ),
    );
  }

  Row _deparmentOption() {
    return

      Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Radio<String>(
          value: "chemist",
          groupValue: _selectedOption,
          onChanged: (value) {
            setState(() {
              _selectedOption = value!;
            });
          },
        ),
        Text("Chemist"),
        Radio<String>(
          value: "doctor",
          groupValue: _selectedOption,
          onChanged: (value) {
            setState(() {
              _selectedOption = value!;
            });
          },
        ),
        Text("Doctor"),
      ],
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

  MissedDoctorReportRes? _missedDoctorReportRes;
  dataFromMissedDoctorReportApi() async {
    setState(() {
      isloading=true;
    });
    _isLoading.value = true;
    final RId = Preferences.getRId();
    final username = Preferences.getUserName();

    try {
      // final missedDOcReportPayload = {
      //   "Rid": RId ?? "",
      //   "companyId": companyID ?? "",
      //   "loginid": username ?? "",
      //   "fromdate": _fromDateController.text,
      //   "todate": _toDateController.text
      // };

      final missedDOcReportPayload = {
        'Rid': RId ?? "",
        'fromdate': _fromDateController.text,
        'todate': _toDateController.text,
        'companyId':companyID ?? "",
        'Type': _selectOrg.value!.type.toString()
      };


      //  Endpoints.GET_DOCTOR_MISS_REPORT,
      Response missedDocReportesponse = await Dio().post(
        Endpoints.GET_MISS,
        data: missedDOcReportPayload,
      );
      print(missedDocReportesponse);
      print(missedDOcReportPayload);
      final missedDocReportResult =
          MissedDoctorReportRes.fromJson(missedDocReportesponse.data);
      _isLoading.value = false;
      setState(() {
        _missedDoctorReportRes = missedDocReportResult;
          isloading=false;

      });
    } on DioException catch (_) {
      setState(() {
        isloading=false;
      });
      showErrorMessage(context, "Error occured!!!");
      _isLoading.value = false;
    }
  }

  dataFromMissedChemistReportApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    final username = Preferences.getUserName();

    try {
      final missedChemistReportPayload = {
        "Rid": RId ?? "",
        "companyId": companyID ?? "",
        "loginid": username ?? "",
        "fromdate": _fromDateController.text,
        "todate": _toDateController.text
      };

      Response missedChemistReportesponse = await Dio().post(
        Endpoints.GET_CHEMIST_MISS_REPORT,
        data: missedChemistReportPayload,
      );
      print(missedChemistReportesponse);
      print(missedChemistReportPayload);
      final missedChemistReportResult =
          MissedDoctorReportRes.fromJson(missedChemistReportesponse.data);
      _isLoading.value = false;
      setState(() {
        _missedDoctorReportRes = missedChemistReportResult;
      });
    } on DioException catch (_) {
      showErrorMessage(context, "Error occured!!!");
      _isLoading.value = false;
    }
  }


}
