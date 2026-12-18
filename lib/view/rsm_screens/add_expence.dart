// ignore_for_file: body_might_complete_normally_nullable, unused_field

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';

import '../../components/cButton.dart';
import '../../components/cTextFormFeild.dart';
import '../../components/is_loading_widget.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/add_expense_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class AddScreenExpence extends StatefulWidget {
  const AddScreenExpence({super.key});

  @override
  State<AddScreenExpence> createState() => _AddScreenExpenceState();
}

class _AddScreenExpenceState extends State<AddScreenExpence> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _workDateController = TextEditingController();
  final TextEditingController _modeController = TextEditingController();
  final TextEditingController _allowenceController = TextEditingController();
  final TextEditingController _miscController = TextEditingController();
  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _totalAmtController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _fareController = TextEditingController();
  // final TextEditingController _discountController = TextEditingController();
  final TextEditingController _grandTotalController = TextEditingController();
  final TextEditingController _diductionController = TextEditingController();

  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final _formKey = GlobalKey<FormState>();
  final companyID = Preferences.getCompanyID();

  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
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
        title: Text(
          "Add Expense",
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.navigate_before, color: cWhiteColor, size: 40),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          // margin: EdgeInsets.symmetric(vertical: 30),
          decoration: BoxDecoration(
            color: cWhiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(Icons.place, color: cblueColor),
                    hGap(5),
                    Text('Place From'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  hintText: 'Enter From place',
                  controller: _fromController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter From place.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.place, color: cblueColor),
                    hGap(5),
                    Text('Place To'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  hintText: "Enter Place To",
                  controller: _toController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Place To.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.work, color: cblueColor),
                    hGap(5),
                    Text('Work Date'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  readOnly: true,
                  hintText: "Enter Work Date",
                  controller: _workDateController,
                  onTap: () => _selectDate(context, _workDateController),
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please select Work Date.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.electric_scooter, color: cblueColor),
                    hGap(5),
                    Text('Mode'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.text,
                  hintText: "Enter Mode",
                  controller: _modeController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Mode.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.currency_rupee, color: cblueColor),
                    hGap(5),
                    Text('Allowance'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.numberWithOptions(decimal: false, signed: false),
                  hintText: "Enter Allowance",
                  controller: _allowenceController,
                  onChanged: ((value){

                      setState(() {
                        _distanceController.clear();
                        _miscController.clear();
                      });



                  }),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Allowance.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.currency_rupee, color: cblueColor),
                    hGap(5),
                    Text('Misc Amount'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.number,
                  hintText: "Enter Misc Amount",
                  controller: _miscController,
                  onChanged: ((value){
                    if(value!="")
                      {
                        double a= double.parse(_allowenceController.text);
                        double b= double.parse(_miscController.text);
                        setState(() {
                          _totalAmtController.text=(a+b).toString();
                        });
                      }

                  }),
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Misc Amount.';
                    }

                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.currency_rupee, color: cblueColor),
                    hGap(5),
                    Text('- Deduction'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.number,
                  hintText: "Enter Deduction Amount",
                  controller: _distanceController,
                  onChanged: ((value){
                    if(value!="")
                    {
                      double a= double.parse(_allowenceController.text);
                      double b= double.parse(_miscController.text);
                      double c= double.parse(_distanceController.text);
                      setState(() {
                        _totalAmtController.text=((a+b)-c).toString();
                      });
                    }

                  }),
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Deduction Amount.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.currency_rupee, color: cblueColor),
                    hGap(5),
                    Text('Total Amount'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.number,
                  hintText: "Enter Total Amount",
                  controller: _totalAmtController,
                  readOnly: true,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Total Amount.';
                    }
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(Icons.note, color: cblueColor),
                    hGap(5),
                    Text('Remark'),
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.text,
                  hintText: "Enter Remark",
                  controller: _remarkController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Remark.';
                    }
                  },
                ),
                vGap(10),
                SizedBox(
                  width: getWidth(context),
                  child: CButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        await addExpense();
                        addExpenseApi();
                      }
                    },
                    color: cblueColor,
                    text: _isLoading.value
                        ? IsLoadingWidget()
                        : Text(
                            "SUBMIT EXPENSE",
                            style: TextStyles.getSubTita16(
                              textColor: cWhiteColor,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> addExpense() async {
    final url = Uri.parse(
      'http://raviestaps-002-site18.gtempurl.com/app/addexpense/',
    );

    final body = {
      "Rid": "1013",
      "placefrom": "bhopal",
      "placeto": "indore",
      "mode": "bus",
      "allowance": "500",
      "fare": "5",
      "remark": "test",
      "distance": "100",
      "misamount": "50",
      "totalamount": "550",
      "deduction": "100",
      "grandtotal": "450",
      "workdate": "28/02/2025",
      "companyId": "2",
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('API Response: $data');

        // Check success
        if (data["result"] == true) {
          print("Expense added successfully!");
        } else {
          print("Failed to add expense: ${data["message"]}");
        }
      } else {
        print("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  addExpenseApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    try {
      final addExpensePayload = {
        "placefrom": _fromController.text,
        "placeto": _toController.text,
        "mode": _modeController.text,
        "Rid": RId ?? "",
        "allowance": _allowenceController.text,
        "fare": _fareController.text,
        "remark": _remarkController.text,
        "distance": _distanceController.text,
        "misamount": _miscController.text,
        "totalamount": _totalAmtController.text,
        "deduction": _diductionController.text,
        "grandtotal": _grandTotalController.text,
        "workdate": _workDateController.text,
        "companyId": companyID ?? "",
      };
      print(addExpensePayload);
      Response addExpenseResponse = await Dio().post(
        Endpoints.ADD_EXPENSE,
        data: addExpensePayload,
      );
      final addExpenseResult = AddExpenseRes.fromJson(addExpenseResponse.data);
      _isLoading.value = false;
      print(
        "Formatted Work Date: ${_workDateController.text}",
      ); // Add this before sending the request

      print(addExpenseResponse);
      print(addExpenseResult);
      if (addExpenseResult.message == "success" &&
          (addExpenseResponse.statusCode == 200 ||
              addExpenseResponse.statusCode == 201)) {
        showSuccessMessage(context, "Expense successful submitted");
      }
    } catch (e) {
      showErrorMessage(context, "Error occured $e");
      _isLoading.value = false;
    }
  }
}

