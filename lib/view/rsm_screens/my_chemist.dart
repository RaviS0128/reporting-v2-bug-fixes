import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;

import '../../constants/cColors.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/delete_chemist_res.dart';
import '../../modals/reporting_res/my_chemist_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class MyChemistScreen extends StatefulWidget {
  const MyChemistScreen({super.key});

  @override
  State<MyChemistScreen> createState() => _MyChemistScreenState();
}

class _MyChemistScreenState extends State<MyChemistScreen> {
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final companyID = Preferences.getCompanyID();
  MyChemistRes? _myChemistRes;

  @override
  void initState() {
    super.initState();
    getChemistDetailApi();
  }

  // API call to fetch chemist details
  Future<void> getChemistDetailApi() async {
    setState(() => _isLoading.value = true);
    final RId = Preferences.getRId();

    try {
      final myChemistPayload = {"Rid": RId ?? "", "companyId": companyID ?? ""};
      Response myChemistResponse = await Dio().post(
        Endpoints.MY_CHEMIST,
        data: myChemistPayload,
      );

      final responseData = myChemistResponse.data;

      if (responseData['result'] == true) {
        final myChemistResult = MyChemistRes.fromJson(responseData);
        setState(() {
          _myChemistRes = myChemistResult;
        });
      } else if (responseData['message'] == 'Record not found!') {
        showErrorMessage(context, "No chemists found.");
      } else {
        showErrorMessage(context, responseData['message'] ?? 'Unknown error occurred');
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred!!!");
    } finally {
      setState(() => _isLoading.value = false);
    }
  }

  // API call to delete a chemist
  Future<void> deleteChemist(String? chemistId, int index) async {
    if (chemistId == null) return;

    try {
      final deletePayload = {"CId": chemistId, "companyId": companyID ?? ""};
      Response deleteResponse = await Dio().post(
        Endpoints.DELETE_CHEMIST,
        data: deletePayload,
      );
      final deleteResult = DeleteChemistRes.fromJson(deleteResponse.data);

      if (deleteResult.message == "success") {
        // Only delete if the deletion is confirmed from the backend
        showSuccessMessage(context, "Chemist successfully deleted!");
        setState(() {
          // Remove the chemist from the list locally
          _myChemistRes?.data?.removeAt(index);
          
          // Handle the empty list case after deletion
          if (_myChemistRes?.data?.isEmpty ?? true) {
            _myChemistRes = null; // Optionally reset the data if no chemists left
          }
        });
      } else {
        showErrorMessage(context, deleteResult.message ?? "Deletion failed!");
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cblueColor,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          "My Chemist",
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.navigate_before, color: cWhiteColor, size: 40),
        ),
      ),
      body: Container(
        height: getHeight(context),
        width: getWidth(context),
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
          color: cWhiteColor,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: _isLoading.value
            ? Center(child: CircularProgressIndicator(color: cblueColor))
            : (_myChemistRes?.data?.isEmpty ?? true)
                ? Image.asset(ImageConstants.noDataFoundPng)
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    itemCount: _myChemistRes?.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      final cDetail = _myChemistRes?.data?[index];
                      return Dismissible(
                        key: Key(cDetail?.cId ?? ''),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Icon(Icons.delete, color: Colors.white, size: 30),
                        ),
                        onDismissed: (direction) async {
                          // Call delete function when item is dismissed
                          await deleteChemist(cDetail?.cId, index);
                        },
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                          decoration: BoxDecoration(
                            color: cWhiteColor,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(color: cGrayColor, blurRadius: 3, spreadRadius: 1, offset: Offset(1, 0))
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleAvatar(radius: 25, child: Icon(Icons.person, size: 30)),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cDetail?.chemistName ?? "",
                                    style: TextStyles.getSubTita16(textColor: cblueColor, fontWeight: FontWeight.w600),
                                  ),
                                  vGap(10),
                                  Row(
                                    children: [
                                      Icon(Icons.local_hospital, color: cblueColor),
                                      hGap(4),
                                      Text(cDetail?.firmName ?? ""),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(Icons.mobile_friendly, color: cblueColor),
                                  hGap(5),
                                  Text(cDetail?.mobileNo ?? ""),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
