import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';

import '../../components/cButton.dart';
import '../../components/cTextFormFeild.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/add_tour_res.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class TourPlanScreen extends StatefulWidget {
  const TourPlanScreen({super.key});

  @override
  _TourPlanScreenState createState() => _TourPlanScreenState();
}

class _TourPlanScreenState extends State<TourPlanScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();

  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();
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
          'Plan Tour',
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
                vGap(10),
                Row(
                  children: [
                    _fromDatePicker(context),
                    hGap(10),
                    _toDatePicker(context),
                  ],
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.location_city,
                      color: cblueColor,
                    ),
                    hGap(4),
                    Text(
                      'Place',
                      style: TextStyles.getSubTita16(textColor: cBlackColor),
                    )
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  controller: _remarkController,
                  hintText: "Enter place",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter place';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.note,
                      color: cblueColor,
                    ),
                    hGap(4),
                    Text(
                      'Remark',
                      style: TextStyles.getSubTita16(textColor: cBlackColor),
                    )
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  controller: _remarkController,
                  hintText: "Enter Remark",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Remark';
                    }
                    return null;
                  },
                ),
                // To Date
                vGap(20),
                // Submit Button
                CButton(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 30,
                    ),
                    color: cblueColor,
                    borderRadius: 10.0,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        await dataFromPlanTourApi();
                      }
                    },
                    text: Text(
                      "SUBMIT TOUR",
                      style: TextStyles.getSubTita16(textColor: cWhiteColor),
                    ))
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
            return 'please Select from date';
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
            return 'Please select to date';
          }
          return null;
        },
      ),
    );
  }

  dataFromPlanTourApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    try {
      DateTime fromDate = _dateFormat.parse(_fromDateController.text);
      DateTime toDate = _dateFormat.parse(_toDateController.text);

      // Calculate the difference in days
      int totalDays =
          toDate.difference(fromDate).inDays + 1; // +1 to include both dates

      final submitLeaveAppPayload = {
        "Rid": RId ?? "",
        "fdate": _fromDateController.text,
        "tdate": _toDateController.text,
        "place": _placeController.text,
        "totaldays": totalDays.toString(),
        "remark": _remarkController.text,
        "companyId": companyID ?? ""
      };
      print(submitLeaveAppPayload.toString());
      Response submitLeaveAppResponse = await Dio().post(
          'http://raviestaps-002-site18.gtempurl.com/app/addtour',
          data: submitLeaveAppPayload);
      final addExpenseResult = AddTourRes.fromJson(submitLeaveAppResponse.data);
      _isLoading.value = false;
      print(submitLeaveAppResponse.toString());
      print(addExpenseResult.toString());
      if (addExpenseResult.message == "success" &&
          (submitLeaveAppResponse.statusCode == 200 ||
              submitLeaveAppResponse.statusCode == 201)) {
        showSuccessMessage(context, "Plan tour successful submitted");
        _fromDateController.clear();
        _toDateController.clear();
        _remarkController.clear();
      }
    } catch (e) {
      showErrorMessage(context, "Error occured $e");
      _isLoading.value = false;
    }
  }
}
