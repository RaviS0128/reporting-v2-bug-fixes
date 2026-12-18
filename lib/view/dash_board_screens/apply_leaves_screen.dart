import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import '../../components/cButton.dart';
import '../../components/cDropDown.dart';
import '../../components/cTextFormFeild.dart';
import '../../components/custom_shape.dart';
import '../../components/is_loading_widget.dart';
import '../../components/progress_indicater_widget.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../utils/local_storage_dart';
import '../../modals/res/get_leave_type_res.dart';
import '../../modals/services/api_services.dart';
class ApplyLeavesScreen extends StatefulWidget {
  const ApplyLeavesScreen({super.key});
  @override
  State<ApplyLeavesScreen> createState() => _ApplyLeavesScreenState();
}
class _ApplyLeavesScreenState extends State<ApplyLeavesScreen> {
  ValueNotifier<LeaveTypeData?> leaveType = ValueNotifier(null);
  final pickDateComtroller = TextEditingController();
  final reasoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final ValueNotifier<bool> _isLoading2 = ValueNotifier(false);
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final rId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final hqId = Preferences.getHqId();

  GetLeaveTypeRes? _leaveTypeRes;
  String  startDate=DateFormat('dd/MM/yyyy').format(DateTime.now());
  String endDate = DateFormat('dd/MM/yyyy').format(DateTime.now());

  void _onSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    setState(() {
      if (args.value is PickerDateRange) {
        startDate = DateFormat('dd/MM/yyyy').format(args.value.startDate);

        endDate =
            DateFormat('dd/MM/yyyy').format(args.value.endDate ?? args.value.startDate);
      }
    });
    setState(() {
      startDateController.text = startDate;
      endDateController.text = endDate;
    });

  }
  Future<void> _showDatePickerDialog(BuildContext context, {required bool isStartDate}) async {
    // DateTime selectedDate = DateTime.now();
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: cPrimeryColor2,
          title: Text('Select a Date'),
          content: Container(
            color: cPrimeryColor2,
            width: getWidth(context),
            height: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SfDateRangePicker(
                  onSelectionChanged: _onSelectionChanged,
                  selectionMode: DateRangePickerSelectionMode.range,
                  enablePastDates: false,
                  initialSelectedRange: PickerDateRange(
                    DateTime.now().subtract(const Duration()),
                    DateTime.now().add(const Duration()),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Get.back();
                },
                child: Text(
                  'Cancel',
                  style: TextStyles.getSubTita16(textColor: cblueColor),
                )),
            TextButton(
              onPressed: () {
                setState(() {}); // Ensures the UI updates
                Get.back();
              },
              child: Text(
                'OK',
                style: TextStyles.getSubTita16(textColor: cblueColor),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cWhiteColor,

      appBar: AppBar(
        leading: backButtonWidget(),
        title: titleWidget(),
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 90,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(ImageConstants.bgImagePng),
                  fit: BoxFit.cover)),
        ),
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          _leaveTypeRes == null
              ? CProgressIndicaterWidget(
            color: cblueColor,
          )
              : Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Container(
                height: getHeight(context),
                width: getWidth(context),
                decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage(
                        ImageConstants.bgImagePng,
                      ),
                      fit: BoxFit.cover),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [

                    Container(
                      height: getHeight(context) / 1.15,
                      decoration: BoxDecoration(
                          color: cPrimeryColor2,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32))),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              vGap(20),
                              selectDateWidget(context),
                              vGap(20),
                              leaveTypeDropdown(),
                              vGap(20),
                              reasoneWidget(),
                              vGap(20),
                              applyLeavesBtnWidget(context),
                              vGap(3)
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CustomPaint(
            foregroundPainter: AppBarPainter(),
            painter: AppBarPainter(),
            child: Container(
              height: 00,
            ),
          ),
        ],
      ),

    );
  }

  Column reasoneWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(CStrings.reason,
            style: TextStyles.getSubTita16(
                textColor: cBlackColor, fontWeight: FontWeight.w600)),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.datetime,


          contentPadding: EdgeInsets.only(left: 10),
          maxLines: 3,
          hintText: CStrings.reason,
          controller: reasoneController,
        )
      ],
    );
  }

  Widget leaveTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(CStrings.leaveType,
            style: TextStyles.getSubTita16(
                textColor: cBlackColor, fontWeight: FontWeight.w600)),
        vGap(5),
        _applyLeaveWidget()
      ],
    );
  }

  Widget _applyLeaveWidget() {
    return ValueListenableBuilder(
        valueListenable: leaveType,
        builder: (context, value, child) {
          return CDropdownButton(
            value: leaveType.value?.leaveType ?? "",
            boaderColor: cGrayColor,
            onChanged: (v) async {
              final slotValue = _leaveTypeRes?.data!
                  .where((element) => element.leaveType == v)
                  .toList();
              leaveType.value = slotValue!.first;
            },
            items: _leaveTypeRes?.data!
                .map((e) => DropdownMenuItem(
                value: e.leaveType ?? "",
                child: Text(
                  e.leaveType ?? "",
                  style: TextStyles.getSubTita16(textColor: cBlackColor),
                )))
                .toList(),
            hintText: Text(
              "Select Leave",
              style: TextStyles.getSubTita16(textColor: cBlackColor),
            ), hint: Text(''),
          );
        });
  }

  Widget backButtonWidget() {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: InkWell(
          onTap: () {
            Get.back();
          },
          child: CircleAvatar(
              backgroundColor: cPrimeryColor2,
              child: SvgPicture.asset(
                ImageConstants.arrowBackIconSvg,
              ))),
    );
  }

  Widget titleWidget() {
    return Text(
      CStrings.applyLeaves,
      style: TextStyle(
          fontSize: 20, fontWeight: FontWeight.bold, color: cWhiteColor),
    );
  }

  Widget selectDateWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Select Date",
            style: TextStyles.getSubTital20(
                textColor: cBlackColor, fontWeight: FontWeight.w600)),
        vGap(10),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("From Date",
                      style: TextStyles.getSubTita16(
                          textColor: cBlackColor, fontWeight: FontWeight.w600)),
                  vGap(4),
                  SizedBox(
                      height: 50,
                      child: CTextFormField(
                        keyboardType: TextInputType.datetime,
                        onTap: () {
                          _showDatePickerDialog(context, isStartDate: true );
                        },
                        hintText: startDate == '' ? 'Select' : startDate,
                        hintstyle:
                        TextStyles.getSubTita16(textColor: cBlackColor),
                        controller: pickDateComtroller,
                        readOnly: true,
                        suffixIcon:
                        Icon(Icons.calendar_today, color: cBlackColor),
                      )),
                ],
              ),
            ),
            hGap(20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("To Date",
                      style: TextStyles.getSubTita16(
                          textColor: cBlackColor, fontWeight: FontWeight.w600)),
                  vGap(4),
                  SizedBox(
                    height: 50,
                    child: CTextFormField(
                      keyboardType: TextInputType.datetime,
                      onTap: () {
                        _showDatePickerDialog(context, isStartDate: true);
                      },
                      hintText: endDate == '' ? 'Select' : endDate,
                      hintstyle:
                      TextStyles.getSubTita16(textColor: cBlackColor),
                      controller: pickDateComtroller,
                      readOnly: true,
                      suffixIcon:
                      Icon(Icons.calendar_today, color: cBlackColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget applyLeavesBtnWidget(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: _isLoading2,
        builder: (context, value, child) {
          return SizedBox(
            child: CButton(
              image: DecorationImage(
                  image: AssetImage(
                    ImageConstants.bgImagePng,
                  ),
                  fit: BoxFit.cover),
              width: getWidth(context) / 1.2,
              text: _isLoading2.value
                  ? IsLoadingWidget()
                  : Text(
                CStrings.applyLeaves,
                style: TextStyles.getSubTital20(),
              ),
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  if (startDate.isEmpty || endDate.isEmpty) {
                    showErrorMessage(context, "Please select a start and end date");
                  } else if (leaveType.value == null) {
                    showErrorMessage(context, "Please select a leave type");
                  } else if (reasoneController.text.trim().isEmpty) {
                    showErrorMessage(context, "Please enter a leave reason");


                  } else {
                    await dataFromApplyLeaveApi();
                  }
                }
              },
            ),
          );
        });
  }
  //apis calling  ----------------------
//leave type api
  dataFromLeavesTypeList() async {
    final userName=Preferences.getUserName();
    _isLoading.value = true;
    try {
      final leavePayload = {
        "GetLeaveType": true,
        "username": userName??"",
      };
      final header = {
        'Ver': ApiServices.apiVer,
        "ApiKey": ApiServices.apiKey,
      };
      Response typeResponse = await Dio().post(ApiServices.baseUrl,
          data: leavePayload, options: Options(headers: header));
      final typeResult = GetLeaveTypeRes.fromJson(typeResponse.data);
      _isLoading.value = false;
      setState(() {
        _leaveTypeRes = typeResult;
      });
    } catch (e) {
      print("Username: $userName");

      print("Selected leave type ID: ${leaveType.value?.id}");
      if (mounted) showServerMessage(context, e.toString());
    }
  }

//apply leave api
  Future<void> dataFromApplyLeaveApi() async {
    // Validate inputs

    if (reasoneController.text.trim().isEmpty) {
      showErrorMessage(context, "Reason is required");
      return;
    }
    if (startDate.trim().isEmpty) {
      showErrorMessage(context, "Start date is required");
      return;
    }
    if (endDate.trim().isEmpty) {
      showErrorMessage(context, "End date is required");
      return;
    }
    if (leaveType.value?.id == null) {
      showErrorMessage(context, "Leave type is required");
      return;
    }

    var headers = {
      'Content-Type': 'application/x-www-form-urlencoded'
    };
    var data = {
      'RId': rId,
      'reason': reasoneController.text.trim(),
      'fromdate': startDate.trim(),
      'todate': endDate.trim(),
      'LId': leaveType.value?.id,
      'companyId': companyID
    };
    var dio = Dio();

    try {
      var response = await dio.request(
        'http://raviestaps-002-site18.gtempurl.com/app/leaveappication/',
        options: Options(
          method: 'POST',
          headers: headers,
        ),
        data: data,
      );

      if (response.statusCode == 200) {
        if (mounted) showSuccessMessage(context, "Leave applied successfully");
        setState(() {
          leaveType.value = null;
          reasoneController.clear();
        });
      } else {
        if (mounted) showErrorMessage(context, "An error occurred");
      }
    } catch (e) {
      print("Error: $e");
      if (e is DioException && e.response?.statusCode == 500) {
        print("Server error - the server failed to fulfill an apparently valid request");
        if (mounted) showErrorMessage(context, "Server error - the server failed to fulfill an apparently valid request");
      } else {
        print("An error occurred: $e");
      }
    }
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  void initState() {
    dataFromLeavesTypeList();
    super.initState();

  }
}

