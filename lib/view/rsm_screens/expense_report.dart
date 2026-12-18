import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';

import '../../constants/cColors.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/expense_report_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class ExpenseReportScreen extends StatefulWidget {
  const ExpenseReportScreen({super.key});

  @override
  _ExpenseReportScreenState createState() => _ExpenseReportScreenState();
}

class _ExpenseReportScreenState extends State<ExpenseReportScreen> {
  final _formKey = GlobalKey<FormState>();

  // TextEditingControllers for the text fields
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();

  // Format for the date
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  ExpenseReportRes? _expenseReportRes;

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

  Future<void> dataFromExpenseReportApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();

    try {
      final expenseReportPayload = {
        "Rid": RId ?? "",
        "fromdate": _fromDateController.text,
        "todate": _toDateController.text,
        "companyId": companyID ?? ""
      };

      print("Response Data >>>>$expenseReportPayload");

      Response expenseReportResponse = await Dio().post(
        Endpoints.EXPENSE_REPORT,
        data: expenseReportPayload,
      );

      final expenseReportResult =
          ExpenseReportRes.fromJson(expenseReportResponse.data);

      if (expenseReportResult.message == 'success') {
        setState(() {
          _expenseReportRes = expenseReportResult;
        });
      } else {
        showErrorMessage(context, expenseReportResult.message ?? "Unknown error");
      }
    } on DioException catch (error) {
      showErrorMessage(context, "Error occurred: $error");
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    dataFromExpenseReportApi();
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
          'Expense Report',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
      ),
      body: Container(
        height: getHeight(context),
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
          color: cWhiteColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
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
                      size: 30,
                      color: cblueColor,
                    ),
                    _toDatePicker(context),
                  ],
                ),
                SizedBox(height: 20),
                ValueListenableBuilder<bool>(
                  valueListenable: _isLoading,
                  builder: (context, isLoading, child) {
                    if (isLoading) {
                      return CircularProgressIndicator(color: cblueColor);
                    }
                    if (_expenseReportRes == null ||
                        _expenseReportRes!.data == null ||
                        _expenseReportRes!.data!.isEmpty) {
                      return Image.asset(ImageConstants.noDataFoundPng);
                    }
                    return Expanded(
                      child: ListView.builder(
                        itemCount: _expenseReportRes?.data?.length ?? 0,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final listData = _expenseReportRes?.data?[index];
                          return _expenseItem(listData);
                        },
                      ),
                    );
                  },
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      dataFromExpenseReportApi();
                    }
                  },
                  child: Text('Fetch Report'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _expenseItem(listData) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      decoration: BoxDecoration(
        color: cWhiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: cGrayColor,
            blurRadius: 3,
            spreadRadius: 1,
            offset: Offset(1, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _dataRow("From Place:", listData?.placefrom ?? ""),
          _dataRow("To Place:", listData?.placeto ?? ""),
          _dataRow("Work Date:", listData?.workdate ?? ""),
          _dataRow("Mode:", listData?.mode ?? ""),
          _dataRow("Allowance:", listData?.allowance ?? ""),
          _dataRow("Misc Amount:", listData?.misamount ?? ""),
          _dataRow("Deduction:", listData?.deduction ?? ""),
          _dataRow("Total Amount:", listData?.totalamount ?? ""),
          _dataRow("Remark:", listData?.remark ?? ""),
        ],
      ),
    );
  }

  Widget _dataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyles.getSubTita15(textColor: cGrayColor)),
        Text(value, style: TextStyles.getSubTita15(textColor: cBlackColor)),
      ],
    );
  }

  Flexible _fromDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _fromDateController,
        readOnly: true,
        decoration: _inputDecoration("From Date"),
        onTap: () => _selectDate(context, _fromDateController),
        validator: (value) =>
            (value == null || value.isEmpty) ? 'Please select a from date' : null,
      ),
    );
  }

  Flexible _toDatePicker(BuildContext context) {
    return Flexible(
      flex: 2,
      child: TextFormField(
        controller: _toDateController,
        readOnly: true,
        decoration: _inputDecoration("To Date"),
        onTap: () => _selectDate(context, _toDateController),
        validator: (value) =>
            (value == null || value.isEmpty) ? 'Please select a to date' : null,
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
}
