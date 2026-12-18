import 'package:dio/dio.dart';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;

import '../../components/cDropDown.dart';
import '../../constants/cColors.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/delete_doctor_res.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/reporting_res/my_doctor_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class MyDoctorScreen extends StatefulWidget {
  const MyDoctorScreen({super.key});

  @override
  State<MyDoctorScreen> createState() => _MyDoctorScreenState();
}

class _MyDoctorScreenState extends State<MyDoctorScreen> {
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final String? companyID = Preferences.getCompanyID();

  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);
  GetTypeRes? _getTypeRes;
  MyDoctorRes? _myDoctorRes;

  @override
  void initState() {
    super.initState();
    //getDoctorDetailApi('1');
    getTypeListApi();
  }

  // Widget to select type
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
                    getDoctorDetailApi(selectedType!.type.toString());
                  }
                },
                items: _getTypeRes?.data?.map((e) => DropdownMenuItem(
                  value: e.typeName,
                  child: Text(
                    e.typeName ?? "",
                    style: TextStyles.getSubTita12(textColor: cBlackColor),
                  ),
                )).toList(),
                hintText: Text(
                  'Select Type',
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ), hint: Text(''),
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
      final typePayload = {"companyId": companyID ?? ""};
      Response typeResponse = await Dio().post(
        Endpoints.GET_TYPE,
        data: typePayload,
      );
      if (typeResponse.data['result'] == true) {
        setState(() {
          _getTypeRes = GetTypeRes.fromJson(typeResponse.data);
        });
      } else {
        showErrorMessage(context, typeResponse.data['message'] ?? 'No data found');
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred while fetching types!");
    } finally {
      _isLoading.value = false;
    }
  }

  // API call to fetch doctor details
  Future<void> getDoctorDetailApi(String typeId) async {
    setState(() => _isLoading.value = true);

    setState(() {
      _myDoctorRes=null;
    });
    final RId = Preferences.getRId();
    try {
      final myDoctorPayload = {
        "Rid": RId ?? '',
        "Type": typeId,
        "companyId": companyID ?? "",
      };

      Response myDoctorResponse = await Dio().post(
        Endpoints.MY_CLIENT,
        data: myDoctorPayload,
      );

      if (myDoctorResponse.data['result'] == true) {
        setState(() {
          _myDoctorRes = MyDoctorRes.fromJson(myDoctorResponse.data);
        });
      } else if (myDoctorResponse.data['message'] == 'fail') {
        showErrorMessage(context, "No clients found.");
      } else {
        showErrorMessage(context, myDoctorResponse.data['message'] ?? 'No data found');
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred while fetching doctor details: $e");
    } finally {
      setState(() => _isLoading.value = false);
    }
  }


  





  

  // Delete doctor functionality
  Future<void> deleteDoctor(String? doctorId, int index) async {
    if (doctorId == null) return;

    try {
      final deletePayload = {"RId": doctorId, "companyId": companyID ?? ""};
      Response deleteResponse = await Dio().post(
        Endpoints.DELETE_DOCTOR,
        data: deletePayload,
      );

      final deleteResult = DeleteDoctorRes.fromJson(deleteResponse.data);

      if (deleteResult.message == "success") {
        showSuccessMessage(context, "Client successfully deleted!");
        setState(() {
          // Remove the deleted doctor/client from the list immediately
          _myDoctorRes?.data?.removeAt(index);

          // Handle empty state after deletion
          if (_myDoctorRes?.data?.isEmpty ?? true) {
            _myDoctorRes = null; // Optionally reset the data if no doctors left
          }
        });
      } else {
        showErrorMessage(context, deleteResult.message ?? "Failed to delete");
      }
    } catch (e) {
      showErrorMessage(context, "Error occurred while deleting: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cblueColor,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text("My Clients", style: TextStyles.getSubTital20(textColor: cWhiteColor)),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.navigate_before, color: cWhiteColor, size: 40),
        ),
      ),
      body: Container(
        height: getHeight(context),
        decoration: BoxDecoration(
          color: cWhiteColor,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child:
                 Column(
                    children: [
                      SizedBox(height: 20),
                      _selectTypeWidget(),
                      _isLoading.value
                          ? Center(child: CircularProgressIndicator(color: cblueColor))
                          : (_myDoctorRes?.data == null || _myDoctorRes!.data!.isEmpty)
                          ? Image.asset(ImageConstants.noDataFoundPng):
                      Expanded(
                        child: ListView.builder(
                          itemCount: _myDoctorRes?.data?.length ?? 0,
                          padding: EdgeInsets.symmetric(vertical: 30),
                          itemBuilder: (context, index) {
                            final details = _myDoctorRes?.data?[index];
                            return Dismissible(
                              key: Key(details?.RId ?? ''),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: Icon(Icons.delete, color: Colors.white, size: 30),
                              ),
                              onDismissed: (direction) async {
                                // Call delete function when item is dismissed
                                await deleteDoctor(details?.RId, index);
                              },
                              child:Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  ),
  shadowColor: cblueColor,
  elevation: 8,
  color: cblueColor,
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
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
            color: cblueColor, // Blue Background
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
             mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    
                    backgroundColor: Colors.white,
                    child: Text(
                details?.Name?.isNotEmpty == true ? details!.Name![0] : "",
                style: TextStyle(
                 
                  fontWeight: FontWeight.bold,
                ),
              ),
                  ),
             
             
              SizedBox(height: 10,),

              Divider(color: Colors.grey.shade600),
              Text(
                details?.Name ?? "",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),


             
            ],
          ),
        ),
      ),

      // Second part with a different color
      Expanded(
        flex: 2,
        child: Container(
          height: 135,
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            color: Colors.white, // Light Grey Background
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                "Org: ${details?.Organization ?? ""}",
                style: TextStyle(
                  color: cblueColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Divider(color: Colors.grey.shade400),
              Text(
                "Phone No: ${details?.mobileNo ?? ""}",
                style: TextStyle(
                  color: cblueColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
               Divider(color: Colors.grey.shade400),
             Text.rich(
  TextSpan(
    children: [
      TextSpan(
        text: ": ${details?.address != null && details!.address!.length > 30 
          ? '${details.address!.substring(0, 30)}...' 
          : details?.address ?? ""}",
        style: TextStyle(
          color: cblueColor,
          fontWeight: FontWeight.bold,
          fontSize: 14, // Slightly larger font size for readability
        ),
      ),
      if (details?.address != null && details!.address!.length > 30)
        TextSpan(
          text: " Read More",
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
            fontSize: 14, // Consistent font size
            decoration: TextDecoration.underline,
            decorationColor: Colors.blue, // Blue underline
            decorationStyle: TextDecorationStyle.solid, // Solid underline
          ),
          recognizer: TapGestureRecognizer()..onTap = () {
            // Show full address in a dialog or navigate to details screen
            showDialog(
             barrierColor: Colors.white70,
              
              context: context,
              builder: (context) => AlertDialog(
                title: Text(
                  "Full Address",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: cblueColor, // Title in blue color
                  ),
                ),
                content: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    details.address!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: cblueColor, // Consistent blue theme
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
    ],
  ),
),


            ],
          ),
        ),
      ),
    ],
  ),
                            ));
                            

                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}















     
