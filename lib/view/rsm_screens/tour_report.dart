// ignore_for_file: unused_field

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';

import '../../constants/cColors.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/tour_report_res.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class TourReportScreen extends StatefulWidget {
  const TourReportScreen({super.key});

  @override
  _TourReportScreenState createState() => _TourReportScreenState();
}

class _TourReportScreenState extends State<TourReportScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();
  // Format for the date
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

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
 
  dataFromTourReportApi();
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
          'Tour Report',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    _fromDatePicker(context),
                    Icon(
                      Icons.navigate_next,
                      size: 50,
                      color: cblueColor,
                    ),
                    _toDatePicker(context),
                  ],
                ),
                vGap(20),
                _tourReportRes == null
                    ? CircularProgressIndicator(
                        color: cblueColor,
                      )
                    : (_tourReportRes!.data == null ||
                            _tourReportRes!.data!.isEmpty)
                        ? Image.asset(ImageConstants.noDataFoundPng)
                        : Expanded(
                            child: ListView.builder(
                              itemCount: _tourReportRes?.data?.length ?? 0,
                              shrinkWrap: true,
                              primary: false,
                              itemBuilder: (context, index) {
                                final listData = _tourReportRes?.data?[index];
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
                                            "Place :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.place ?? "",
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
                                            "From Date :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.fdate ?? "",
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
                                            "To Date :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.tdate ?? "",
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
                                            "Total Days :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.totaldays ?? "",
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
                                            "Remark :",
                                            style: TextStyles.getSubTita15(
                                                textColor: cGrayColor),
                                          ),
                                          Text(
                                            listData?.remark ?? "",
                                            style: TextStyles.getSubTita15(
                                                textColor: cBlackColor),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          )
                // Submit Button
              ],
            ),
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

  TourReportRes? _tourReportRes;
  dataFromTourReportApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    try {
      final tourReportPayload = {
        "Rid": RId,
        "fromdate": _fromDateController.text,
        "todate": _toDateController.text,
        "companyId": companyID ?? ""
      };

      Response tourReportesponse = await Dio().post(
        'http://api.wellpetpharma.com/app/gettourreport',
        data: tourReportPayload,
      );
      print(tourReportesponse.toString());
      print(tourReportPayload.toString());
      final tourReportResult = TourReportRes.fromJson(tourReportesponse.data);
      _isLoading.value = false;
      setState(() {
        _tourReportRes = tourReportResult;
      });
    } on DioException catch (_) {
      // showErrorMessage(context, "Error occured!!!$_");
      _isLoading.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    dataFromTourReportApi();
  }
}
