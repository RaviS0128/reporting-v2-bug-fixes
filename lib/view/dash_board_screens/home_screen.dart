// ignore_for_file: unused_field, unnecessary_null_comparison, unnecessary_cast

import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' as gett;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reportingplush/components/GDateTime.dart';
import 'package:reportingplush/staticString.dart';
import 'package:sizer/sizer.dart';
import '../../components/cButton.dart';
import '../../components/cDropDown.dart';
// import '../../components/custom_shape.dart';
// import '../../modals/res/months_list.dart';
import '../../components/progress_indicater_widget.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../modals/GetAttResponse/get_att_response.dart';
import '../../modals/reporting_res/area_list_res.dart';
import '../../modals/reporting_res/doctor_list.dart';
import '../../modals/reporting_res/get_check_in_data_res.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/reporting_res/submit_check_in_data_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';
import '../rsm_screens/TackOrderScreen.dart';
import '../rsm_screens/add_note.dart';
import 'package:http/http.dart' as http;

import '../rsm_screens/add_plan.dart';
import '../rsm_screens/view_plan.dart';
import 'drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _address;
  String formattedDate = DateFormat('EEEE,MMMM d').format(DateTime.now());
  String formattedTime = DateFormat.Hm().format(DateTime.now());

  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final ValueNotifier<bool> _isLoading2 = ValueNotifier(false);
  bool _checkedIn = false;
  XFile? _capturedImage;
  Position? position;
  Position? _currentPosition;
  final String _selectedImage = '';
  String selectedDepartment = '';
  final id = Preferences.getAreaId();
  final List<String> departmentList = ['Doctor', 'Chemist'];
  final loginid = Preferences.getUserName();
  final address = Preferences.getAddress();
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final hQ = Preferences.getHqName();
  final name = Preferences.getName();
  final post = Preferences.getPost();
  final email = Preferences.getEmail();
  final Type = Preferences.getType();
  final isSelfiee = Preferences.getSelfee();
  final tillValidate = Preferences.getValidateTill();
  bool _isLoadingdaily = false;

  // final List chemist = ["", ""];
  String selectChemist = '';
  final ValueNotifier<DoctorData?> _selectChemist = ValueNotifier(null);
  final ValueNotifier<AreaData?> _selectArea = ValueNotifier(null);
  final ValueNotifier<DoctorData?> _selectDoctor = ValueNotifier(null);
  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);
  AreaListRes? _areaListRes;
  GetData? _getData;
  String? dept, area;
  GetCheckInDataRes? _getCheckInDataRes;
  GetCheckInDataRes? _getCheckInDataResnew;
  String clienSelectedName = "";

  bool ischeckInLogin = false;

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  final type = Preferences.getType();
  final areaName = Preferences.getAreaId();

  getDepartmentValue() {
    return dept == "Doctor"
        ? "1"
        : dept == "Chemist"
        ? "2"
        : "";
  }

  getDepartmentValuenew(dynamic type) {
    if (_getTypeRes != null && _getTypeRes!.data != null) {
      final typeData = _getTypeRes!.data!.firstWhere(
        (element) => element.type.toString() == type.toString(),
        orElse: () => typeListData(typeName: "", type: 0),
      );
      if (typeData.typeName != null && typeData.typeName!.isNotEmpty) {
        return typeData.typeName;
      }
    }
    return type.toString() == "1"
        ? "Doctor"
        : type.toString() == "2"
        ? "Chemist"
        : "";
  }
  final service = FlutterBackgroundService();




  //  selectedDepartment
  @override
  Widget build(BuildContext context) {

    print("print------type-->$dept");
    return Scaffold(
      backgroundColor: cPrimeryColor2,
      appBar: AppBar(backgroundColor: cPrimeryColor2),
      drawer: DrawerPage(),
      body: ValueListenableBuilder<bool>(
        valueListenable: _isLoading,
        builder: (context, loading, child) {
          return _areaListRes == null
              ? Center(child: CircularProgressIndicator())
              : Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(
                      color: cPrimeryColor2,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SizedBox(
                      width: getWidth(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _logoWithNotification(),

                            _employeeDetails(),
                            vGap(10),
                            Visibility(
                              visible:  isClockIn==true,
                              child: Card(
                                color: Colors.white,
                                child: Container(
                                  width: getWidth(context),
                                  padding: EdgeInsets.all(10.0),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("Note : "),
                                          Text("If you terminate the app, you will clock out",
                                            style: TextStyle(fontWeight: FontWeight.bold,color: Colors.redAccent),),
                                        ],
                                      ),

                                    ],
                                  ),
                                ),
                              ),
                            ),
                            vGap(10),
                            _clockInOutWidget(_getCheckInDataRes),
                            vGap(30),


                            _effectiveOverWidget(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
        },
      ),
    );
  }

  Widget _logoWithNotification() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {},
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Reporting",
                style: TextStyles.getSubTital24(textColor: cblueColor),
              ),
              Text(
                "+",
                style: TextStyles.getSubTital24(
                  textColor: cGreenColor,
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _employeeDetails() {
    return InkWell(
      onTap: () {
        gett.Get.toNamed(AppRoutes.profileScreen);
      },
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CachedNetworkImage(
                    imageUrl: "",
                    imageBuilder: (context, imageProvider) {
                      return Container(
                        width: (getHeight(context) / 15 * 1.2) - 10,
                        height: (getHeight(context) / 15 * 1.2) - 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) =>
                            CProgressIndicaterWidget(),
                    errorWidget:
                        (context, url, error) => CircleAvatar(
                          backgroundColor: cBgColor2,
                          radius: (getHeight(context) / 26 * 1.2) - 10,
                          backgroundImage: AssetImage(
                            ImageConstants.empoyeeIconPng,
                          ),
                        ),
                  ),
                  hGap(10),
                  SizedBox(
                    width: getWidth(context) / 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.getSubTita16(
                            fontWeight: FontWeight.w600,
                            textColor: cBlackColor,
                          ),
                        ),
                        Text(
                          "Designation: ${post ?? ""}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.getSubTita14(
                            textColor: cGrayColor6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "HeadQuater: ${hQ ?? ""}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.getSubTita14(
                            textColor: cGrayColor6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 20,
                color: cBlackColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  int attIn=0;
  int attOut=0;
  getStatus() async {
    try {



      DateTime now = DateTime.now();
      String formattedDate = DateFormat('dd/MM/yyyy').format(now);


    final payload = {
      'RId':RId,
       'companyId': companyID,
       'currentdate': formattedDate,
    };
    Response response = await Dio().post(
      Endpoints.GET_Att_STATUS,
      data: payload,
    );
    print(" getStatus:$payload ");
    print(" getStatus:${response.statusCode} ");
    print(" getStatus:${response.data} ");

      final data = jsonDecode(json.encode(response.data));

      if(data["result"].toString()=="false")
        {
          print(" getClockin:${data["message"]} ");

         // showErrorMessage(context, data["message"]);
          attIn=  0;
          attOut= 0;
          clockinTime="00:00";
          clockoutTime = "00:00";

        }
      else
        {
          GetAttStatus model = GetAttStatus.fromJson(response.data);

          print(" getStatus>>>>>>>>>>>>>>:${model.data} ");

          if(model.data.isNotEmpty) {
            attIn=  model.data[0].attIn;
            attOut= model.data[0].attOut;
            clockinTime=gettimeformate(model.data[0].clockinTime!);
            clockoutTime=gettimeformate(model.data[0].clockoutTime!);
          }
        }




    setState((){});
    } catch (e) {
      print("Error fetching check-in data: 1 $e");
    }
  }
gettimeformate(String timestamp){
  DateTime dt = DateTime.parse(timestamp);

  int hour = dt.hour;
  int minute = dt.minute;

  return "$hour:$minute";

}

  bool isClockIn =false;
  Widget _clockInOutWidget(GetCheckInDataRes? getCheckInDataRes) {
    final locdate = _getCheckInDataRes?.data?[0];
    String formatDateTime(double? timestamp) {
      if (timestamp == null) return "--:--";
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(
        timestamp.toInt() * 1000,
      );
      return DateFormat('HH:mm').format(dateTime);
    }

    return Row(
      children: [
        Flexible(
          flex: 1,
          child: InkWell(
            onTap: (){

              if(attIn==0) {

                getClockin();
              }




            },
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(ImageConstants.bgImagePng),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    vGap(12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                           clockinTime,
                          style: TextStyles.getSubTital20(textColor: cWhiteColor),
                        ),
                        SvgPicture.asset(ImageConstants.timerIconSvg),
                      ],
                    ),
                    Text(
                      CStrings.clockIn,
                      style: TextStyles.getSubTita16(textColor: cWhiteColor),
                    ),
                    vGap(12),
                  ],
                ),
              ),
            ),
          ),
        ),
        hGap(15),
        Flexible(
          flex: 1,
          child: InkWell(
            onTap: (){

              if(attOut==0) {
                isClockIn = false;
                setState(() {});
                MyHomeDialog.alertShow(
                    context, "Are you sure you want to Clock Out", () {
                  getClockOut();
                  Navigator.pop(context);
                });
                setState(() {});
              }

            },
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(ImageConstants.bgImagePng),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    vGap(12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          clockoutTime,
                          style: TextStyles.getSubTital20(textColor: cWhiteColor),
                        ),
                        SvgPicture.asset(ImageConstants.timerIconSvg),
                      ],
                    ),
                    Text(CStrings.clockOut, style: TextStyles.getSubTita15()),
                    vGap(12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  showAlertBox(BuildContext context) {
    String selectedOption = ''; // Default selection
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Select an Option"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    toggleable: true,
                    title: Text('Add Note'),
                    value: 'Add Note',
                    groupValue: selectedOption,
                    onChanged: (value) {
                      setState(() {
                        gett.Get.back();
                        gett.Get.to(
                          () => FileDCRScreen(
                            docId: _selectDoctor.value?.ClientId ?? "",
                            areaId: _selectArea.value?.areaId ?? "",
                            latitude: position?.latitude ?? _currentPosition?.latitude ?? 0.0,
                            longitude: position?.longitude ?? _currentPosition?.longitude ?? 0.0,
                            type: dept,
                            getCheckInDataResnew: _getCheckInDataResnew,
                            areaName: getAreaNameById(
                              _getCheckInDataResnew!.data![0].areaId ?? 0,
                            ),
                            clientName: clienSelectedName,
                          ),
                        );

                          print('Add note');

                        selectedOption = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    toggleable: true,
                    title: Text('Track Order'),
                    value: 'Track Order',
                    groupValue: selectedOption,
                    onChanged: (value) {
                      setState(() {

                        gett.Get.back();
                        gett.Get.to(
                              () => TackOrderScreen(
                            docId: _selectDoctor.value?.ClientId ?? "",
                            areaId: _selectArea.value?.areaId ?? "",
                            latitude: position?.latitude ?? _currentPosition?.latitude ?? 0.0,
                            longitude: position?.longitude ?? _currentPosition?.longitude ?? 0.0,
                            type: dept,
                            getCheckInDataResnew: _getCheckInDataResnew,
                            areaName: getAreaNameById(
                              _getCheckInDataResnew!.data![0].areaId ?? 0,
                            ),
                            clientName: clienSelectedName,
                          ),
                        );
                        print('TRack order');
                        selectedOption = value!;
                      });
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _effectiveOverWidget(BuildContext context) {
    final int? docId = _getCheckInDataRes?.data?[0].ClientId;
    final int? areaId = _getCheckInDataRes?.data?[0].areaId;
    final int? dptType = _getCheckInDataRes?.data?[0].type;

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: cWhiteColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  'My Visit',
                  style: TextStyles.getSubTital24(fontWeight: FontWeight.w500),
                ),
                Divider(color: cBlackColor, thickness: 0.2),

                _getCheckInDataResnew != null
                    ? Container(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            vGap(5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Org Type: ${getDepartmentValuenew(_getCheckInDataResnew!.data![0].type ?? 0)}',
                                ),
                              ],
                            ),
                            vGap(10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Area: ${getAreaNameById(areaId ?? 0)}'),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Client: $clienSelectedName',

                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                    : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          vGap(5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Org Type:'),
                             // _selectDepartmentWidget(),


                            ],
                          ),
                          vGap(5),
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
                          vGap(10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text('Area:'), ],
                          ),
                          _selectAreaWidget(),
                          vGap(10),
                          selectedDepartment == ""
                              ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Name:',
                                    style: TextStyles.getSubTita16(),
                                  ),
                                  //_selectChemistWidget(),
                                ],
                              )
                              : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Client:',
                                    style: TextStyles.getSubTita16(),
                                  ),
                                //  _selectDoctorWidget(),
                                ],
                              ),
                          selectedDepartment == ""?  _selectChemistWidget():Container(),
                        ],
                      ),
                    ),
                /*   _getCheckInDataRes == null
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        vGap(5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Org Type:'),
                            _selectDepartmentWidget(),
                          ],
                        ),
                        vGap(10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Area:'),
                            _selectAreaWidget(),
                          ],
                        ),
                        vGap(10),
                        selectedDepartment == ""
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Name:',
                                    style: TextStyles.getSubTita16(),
                                  ),
                                  _selectChemistWidget(),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Doctor:',
                                    style: TextStyles.getSubTita16(),
                                  ),
                                  _selectDoctorWidget(),
                                ],
                              )
                      ],
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        vGap(5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Org Type: ${_selectOrg.value?.typeName}'),
                          ],
                        ),
                        vGap(10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Area: ${getAreaNameById(areaId ?? 0)}'),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Doctor: ${getDoctorNameById(docId ?? 0)}',
                              style: TextStyles.getSubTita16(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),*/
                vGap(20),
                _selectChemist.value == null
                    ? Container()
                    : _getCheckInDataRes != null
                    ? Container()
                    :

                ischeckInLogin?CircularProgressIndicator():
                SizedBox(
                      width: getWidth(context) / 1.4,
                      height: 45,
                      child: CButton(
                        borderRadius: 8,
                        color: cBlueColor,
                        text: Text(
                          "CHECK IN",
                          style: TextStyles.getSubTita16(
                            textColor: cWhiteColor,
                          ),
                        ),
                        onPressed: () {
                          log(
                            ">>>>${_selectChemist.value!.ClientId.toString()}",
                          );
                          log(">>>>${_selectOrg.value!.type}");
                          log("isSelfiee>>>>$isSelfiee");


                          if (isSelfiee == "1")
                          {
                            _openCameraAndCheckin();
                          } else {
                            _directCheckIn();
                          }
                        },
                      ),
                    ),
                _getCheckInDataRes == null
                    ? Container()
                    : SizedBox(
                      width: getWidth(context) / 1.4,
                      height: 45,
                      child: CButton(
                        borderRadius: 8,
                        color: cBlueColor,
                        text: Text(
                          "CHECK OUT",
                          style: TextStyles.getSubTita16(
                            textColor: cWhiteColor,
                          ),
                        ),
                        onPressed: () {
                          showAlertBox(context);
                        },
                      ),
                    ),

                _getCheckInDataRes == null
                    ? Container()
                    : SizedBox(
                      width: getWidth(context) / 1.4,
                      height: 45,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.access_time, color: cBlackColor),
                          SizedBox(width: 5),
                          Text(
                            CStrings.lbl_Intime,
                            style: TextStyles.getSubTita14(
                              textColor: cBlackColor,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            GDateTime.getTimeFormat(
                              _getCheckInDataResnew!.data![0].locdateIn!,
                            ),
                            style: TextStyles.getSubTita13(
                              textColor: cBlackColor,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          vGap(10),
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Container(
              width: getWidth(context),
              decoration: BoxDecoration(
                color: cWhiteColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: cBgColor3,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: (){
                            fetchDailyActivities();
                          },
                          child: Text(
                            "Today's",
                            style: TextStyles.getSubTital20(
                              textColor: cWhiteColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert_outlined,
                            color: cWhiteColor,
                          ),
                          onSelected: (value) async {
                            if (value == 'addplan') {
                              gett.Get.to(() => AddPlanScreen(plan: null,))!.then((value){
                                fetchDailyActivities();
                              });
                            } else if (value == 'viewplan') {
                              gett.Get.to(() => ViewPlanScreen());
                            } else {
                              gett.Get.snackbar(
                                "No Plans",
                                "No plans found for the selected criteria.",
                              );
                            }
                          },
                          itemBuilder: (BuildContext context) {
                            return [
                              PopupMenuItem<String>(
                                value: 'addplan',
                                child: Text('Add Plan'),
                              ),
                              PopupMenuItem<String>(
                                value: 'viewplan',
                                child: Text('View Plan'),
                              ),
                            ];
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          planlist.isEmpty?Container(): ListView.builder(
            itemCount: planlist.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              var activity = planlist[index];
              return Dismissible(
                  key: Key(activity.planId.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    return await _confirmDelete(
                      context,
                      activity.planId,
                      activity.companyId,
                    );
                  },
                  onDismissed: (direction) async {
                    await deletePlan(
                      activity.planId,
                      activity.companyId.toString(),
                    );
                    _loadData(); // Refresh the list after deletion
                  },
                  child:
                  Card(
                    color: Colors.white,
                    child: SizedBox(
                      height: 120,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Container(
                              width: 100,
                              height: 120,

                              decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10.0),
                                    bottomLeft: Radius.circular(10.0),
                                  )
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 40,
                                    width: 40,
                                    child: CircleAvatar(

                                      backgroundColor: Colors.white,
                                      child: Text(

                                        activity.name.isNotEmpty
                                            ? activity.name[0]
                                            : "?",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    activity.name,
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12
                                    ),
                                  ),
                                  Text(
                                    activity.planDate,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                              flex: 7,
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                margin: EdgeInsets.only(left: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Type :",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          " ${activity.type}",
                                          style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          "Area :",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          " ${activity.areaname}",
                                          style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),

                                    Row(
                                      children: [
                                        Text(
                                          "Remark :",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(
                                          width: (MediaQuery.of(context).size.width*0.4),
                                          child: Text(
                                            " ${activity.remark}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    InkWell(
                                      onTap: (){
                                        if(activity.IsCompleted==0)
                                        {
                                          getCompletePaln(activity.planId.toString());
                                        }

                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 3,vertical: 3),
                                        margin: EdgeInsets.symmetric(horizontal: 5),
                                        decoration: BoxDecoration(
                                            color: Colors.blue,
                                            borderRadius: BorderRadius.all(Radius.circular(5.0))
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text( activity.IsCompleted==0?"Complete Now":"Completed",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),),

                                          ],
                                        ),
                                      ),
                                    ),

                                  ],

                                ),
                              )),

                        ],
                      ),
                    ),
                  )

                /*Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        shadowColor: Colors.blue,
                        elevation: 8,
                        color: Colors.blue,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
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
                                  color: Colors.blue,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.white,
                                      child: Text(
                                        activity.name.isNotEmpty
                                            ? activity.name[0]
                                            : "?",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24,
                                        ),
                                      ),
                                    ),
                                    Divider(color: Colors.grey.shade600),
                                    Text(
                                      activity.name,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Divider(color: Colors.grey.shade600),
                                    Text(
                                      activity.planDate,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
                                  color: Colors.white,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Type: ${activity.type}",
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Divider(color: Colors.grey.shade400),
                                    Text(
                                      "Area: ${activity.areaname}",
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Divider(color: Colors.grey.shade400),
                                    Text(
                                      "Month: ${activity.month}",
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),*/
              );
            },
          )

          // FutureBuilder<List<DailyActivity>>(
          //   future: fetchDailyActivities(),
          //   builder: (context, snapshot) {
          //     if (snapshot.connectionState == ConnectionState.waiting) {
          //       return Center(child: CircularProgressIndicator());
          //     } else if (snapshot.hasError) {
          //       // Add No Available Card
          //       return Center(child: Text('No Plan Found'));
          //     } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          //       return
          //         ListView.builder(
          //         itemCount: snapshot.data!.length,
          //         shrinkWrap: true,
          //         physics: NeverScrollableScrollPhysics(),
          //         itemBuilder: (context, index) {
          //           var activity = snapshot.data![index];
          //           return Dismissible(
          //             key: Key(activity.planId.toString()),
          //             direction: DismissDirection.endToStart,
          //             background: Container(
          //               color: Colors.red,
          //               alignment: Alignment.centerRight,
          //               padding: EdgeInsets.symmetric(horizontal: 20),
          //               child: Icon(Icons.delete, color: Colors.white),
          //             ),
          //             confirmDismiss: (direction) async {
          //               return await _confirmDelete(
          //                 context,
          //                 activity.planId,
          //                 activity.companyId,
          //               );
          //             },
          //             onDismissed: (direction) async {
          //               await deletePlan(
          //                 activity.planId,
          //                 activity.companyId.toString(),
          //               );
          //               _loadData(); // Refresh the list after deletion
          //             },
          //             child:
          //             Card(
          //               color: Colors.white,
          //               child: Container(
          //                 height: 120,
          //                 child: Row(
          //                   children: [
          //                     Expanded(
          //                       flex: 3,
          //                       child: Container(
          //                         width: 100,
          //                         height: 120,
          //
          //                         decoration: BoxDecoration(
          //                             color: Colors.blue,
          //                           borderRadius: BorderRadius.only(
          //                             topLeft: Radius.circular(10.0),
          //                             bottomLeft: Radius.circular(10.0),
          //                           )
          //                         ),
          //                         child: Column(
          //                           mainAxisAlignment: MainAxisAlignment.center,
          //                           children: [
          //                             Container(
          //                               height: 40,
          //                               width: 40,
          //                               child: CircleAvatar(
          //
          //                                 backgroundColor: Colors.white,
          //                                 child: Text(
          //
          //                                   activity.name.isNotEmpty
          //                                       ? activity.name[0]
          //                                       : "?",
          //                                   style: TextStyle(
          //                                     color: Colors.black,
          //                                     fontWeight: FontWeight.bold,
          //                                     fontSize: 24,
          //                                   ),
          //                                 ),
          //                               ),
          //                             ),
          //                             Text(
          //                               activity.name,
          //                               style: TextStyle(
          //                                 color: Colors.white,
          //                                 fontWeight: FontWeight.bold,
          //                                 fontSize: 12
          //                               ),
          //                             ),
          //                             Text(
          //                               activity.planDate,
          //                               style: TextStyle(
          //                                 color: Colors.white,
          //                                 fontWeight: FontWeight.bold,
          //                               ),
          //                             ),
          //                           ],
          //                         ),
          //                       ),
          //                     ),
          //                     Expanded(
          //                         flex: 7,
          //                         child: Container(
          //                           padding: EdgeInsets.symmetric(vertical: 10),
          //                           margin: EdgeInsets.only(left: 5),
          //                           child: Column(
          //                             crossAxisAlignment: CrossAxisAlignment.start,
          //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //                             children: [
          //                               Row(
          //                                 children: [
          //                                   Text(
          //                                     "Type :",
          //                                     style: TextStyle(
          //                                       color: Colors.black,
          //                                       fontWeight: FontWeight.bold,
          //                                     ),
          //                                   ),
          //                                   Text(
          //                                     " ${activity.type}",
          //                                     style: TextStyle(
          //                                       color: Colors.blue,
          //                                       fontWeight: FontWeight.bold,
          //                                     ),
          //                                   ),
          //                                 ],
          //                               ),
          //                               Row(
          //                                 children: [
          //                                   Text(
          //                                     "Area :",
          //                                     style: TextStyle(
          //                                       color: Colors.black,
          //                                       fontWeight: FontWeight.bold,
          //                                     ),
          //                                   ),
          //                                   Text(
          //                                     " ${activity.areaname}",
          //                                     style: TextStyle(
          //                                       color: Colors.blue,
          //                                       fontWeight: FontWeight.bold,
          //                                     ),
          //                                   ),
          //                                 ],
          //                               ),
          //
          //                               Row(
          //                                 children: [
          //                                   Text(
          //                                     "Remark :",
          //                                     style: TextStyle(
          //                                       color: Colors.black,
          //                                       fontWeight: FontWeight.bold,
          //                                     ),
          //                                   ),
          //                                   Container(
          //                                     width: (MediaQuery.of(context).size.width*0.4),
          //                                     child: Text(
          //                                       " ${activity.remark}",
          //                                       maxLines: 1,
          //                                       overflow: TextOverflow.ellipsis,
          //                                       style: TextStyle(
          //                                         color: Colors.blue,
          //                                         fontWeight: FontWeight.bold,
          //                                       ),
          //                                     ),
          //                                   ),
          //                                 ],
          //                               ),
          //
          //                               InkWell(
          //                                 onTap: (){
          //                                   if(activity.IsCompleted==0)
          //                                     {
          //                                       getCompletePaln(activity.planId.toString());
          //                                     }
          //
          //                                 },
          //                                 child: Container(
          //                                   padding: EdgeInsets.symmetric(horizontal: 3,vertical: 3),
          //                                   margin: EdgeInsets.symmetric(horizontal: 5),
          //                                   decoration: BoxDecoration(
          //                                       color: Colors.blue,
          //                                       borderRadius: BorderRadius.all(Radius.circular(5.0))
          //                                   ),
          //                                   child: Row(
          //                                     mainAxisAlignment: MainAxisAlignment.center,
          //                                     children: [
          //                                       Text( activity.IsCompleted==0?"Complete Now":"Completed",
          //                                         style: TextStyle(
          //                                             fontSize: 12,
          //                                             color: Colors.white),),
          //
          //                                     ],
          //                                   ),
          //                                 ),
          //                               ),
          //
          //                             ],
          //
          //                                                         ),
          //                         )),
          //
          //                   ],
          //                 ),
          //               ),
          //             )
          //
          //             /*Card(
          //               shape: RoundedRectangleBorder(
          //                 borderRadius: BorderRadius.all(Radius.circular(10)),
          //               ),
          //               shadowColor: Colors.blue,
          //               elevation: 8,
          //               color: Colors.blue,
          //               child: Row(
          //                 mainAxisAlignment: MainAxisAlignment.center,
          //                 crossAxisAlignment: CrossAxisAlignment.center,
          //                 children: [
          //                   Expanded(
          //                     flex: 1,
          //                     child: Container(
          //                       height: 135,
          //                       padding: EdgeInsets.all(10),
          //                       decoration: BoxDecoration(
          //                         borderRadius: BorderRadius.only(
          //                           topLeft: Radius.circular(10),
          //                           bottomLeft: Radius.circular(10),
          //                         ),
          //                         color: Colors.blue,
          //                       ),
          //                       child: Column(
          //                         crossAxisAlignment: CrossAxisAlignment.center,
          //                         children: [
          //                           CircleAvatar(
          //                             backgroundColor: Colors.white,
          //                             child: Text(
          //                               activity.name.isNotEmpty
          //                                   ? activity.name[0]
          //                                   : "?",
          //                               style: TextStyle(
          //                                 color: Colors.black,
          //                                 fontWeight: FontWeight.bold,
          //                                 fontSize: 24,
          //                               ),
          //                             ),
          //                           ),
          //                           Divider(color: Colors.grey.shade600),
          //                           Text(
          //                             activity.name,
          //                             style: TextStyle(
          //                               color: Colors.white,
          //                               fontWeight: FontWeight.bold,
          //                             ),
          //                           ),
          //                           Divider(color: Colors.grey.shade600),
          //                           Text(
          //                             activity.planDate,
          //                             style: TextStyle(
          //                               color: Colors.white,
          //                               fontWeight: FontWeight.bold,
          //                             ),
          //                           ),
          //                         ],
          //                       ),
          //                     ),
          //                   ),
          //                   Expanded(
          //                     flex: 2,
          //                     child: Container(
          //                       height: 135,
          //                       padding: EdgeInsets.all(10),
          //                       decoration: BoxDecoration(
          //                         borderRadius: BorderRadius.only(
          //                           topRight: Radius.circular(10),
          //                           bottomRight: Radius.circular(10),
          //                         ),
          //                         color: Colors.white,
          //                       ),
          //                       child: Column(
          //                         crossAxisAlignment: CrossAxisAlignment.center,
          //                         children: [
          //                           Text(
          //                             "Type: ${activity.type}",
          //                             style: TextStyle(
          //                               color: Colors.blue,
          //                               fontWeight: FontWeight.bold,
          //                             ),
          //                           ),
          //                           Divider(color: Colors.grey.shade400),
          //                           Text(
          //                             "Area: ${activity.areaname}",
          //                             style: TextStyle(
          //                               color: Colors.blue,
          //                               fontWeight: FontWeight.bold,
          //                             ),
          //                           ),
          //                           Divider(color: Colors.grey.shade400),
          //                           Text(
          //                             "Month: ${activity.month}",
          //                             style: TextStyle(
          //                               color: Colors.blue,
          //                               fontWeight: FontWeight.bold,
          //                             ),
          //                           ),
          //                         ],
          //                       ),
          //                     ),
          //                   ),
          //                 ],
          //               ),
          //             ),*/
          //           );
          //         },
          //       );
          //     }
          //     return Center(child: Text('No activities found'));
          //   },
          //
          // ),
        ],
      ),
    );
  }
  List<DailyActivity>  planlist=[];

  Future<List<DailyActivity>> fetchDailyActivities() async {
    setState((){
      planlist.clear();
    });
    final String apiUrl =
        'http://raviestaps-002-site18.gtempurl.com/app/dailyactivity/';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Rid': RId,
        'currentdate': DateFormat('dd/MM/yyyy').format(DateTime.now()),
        'companyId': companyID,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      print('API plan Response: $responseData'); // Debugging step

      if (responseData.containsKey('Data')) {
        if (responseData['Data'] is String) {
          throw Exception("API returned a String instead of a List");
        } else if (responseData['Data'] is List) {
          final List<dynamic> data = responseData['Data'];
                 planlist =  data.map((json) => DailyActivity.fromJson(json)).toList();

          setState((){

          });
          return data.map((json) => DailyActivity.fromJson(json)).toList();
        } else {
          throw Exception('Unexpected API response format');
        }
      } else {
        throw Exception('Missing "Data" key in API response');
      }
    } else {
      throw Exception('Failed to load daily activities');
    }
  }

  // Function to delete a plan
  Future<void> deletePlan(int planId, String companyId) async {
    final String url =
        "http://raviestaps-002-site18.gtempurl.com/app/deleteplan/";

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

  Future<bool?> _confirmDelete(
    BuildContext context,
    int planId,
    int companyId,
  ) async {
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

  getDoctorNameById(int id) {
    DoctorData? doctor = _doctorListRes?.data?.firstWhere(
      (doctor) => doctor.ClientId == id,
      orElse:
          () => DoctorData(ClientId: 0, DRName: "Unknown Doctor", dName: ''),
    );
    return doctor?.DRName;
  }

  getAreaNameById(int id) {
    print("getAreaNameById>>>>>${json.encode(_areaListRes!.data)}");
    AreaData? area = _areaListRes?.data?.firstWhere(
      (area) => area.areaId == id,
      orElse: () => AreaData(areaId: 0, area: "Unknown Area"),
    );
    return area?.area;
  }

  String? DeptType;
  Widget _selectDepartmentWidget() {
    return SizedBox(
      width: (getWidth(context) / 2),
      child: CDropdownButton(
        borderRadius: BorderRadius.circular(5),
        value: _selectOrg.value?.typeName ?? "",
        boaderColor: cblueColor2,
        onChanged: (v) {
          var selectedType = _getTypeRes?.data?.firstWhere(
            (e) => e.typeName == v,
            orElse: () => typeListData(typeName: "", type: 0),
          );

          if (selectedType?.type != 0) {
            _selectOrg.value = selectedType;

            print(selectedType!.toJson().toString());
            setState(() {
              Preferences.setType(_selectOrg.value?.type?.toString() ?? "");
            });
          }
        },
        items:
            _getTypeRes?.data
                ?.map(
                  (e) => DropdownMenuItem(
                    value: e.typeName,
                    child: Text(
                      e.typeName ?? "",
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                  ),
                )
                .toList(),
        hintText: Text(
          'Select Org Type',
          style: TextStyles.getSubTita12(textColor: cBlackColor),
        ),
        hint: Text(''),
      ),
    );
  }

  String? areaId;
  Widget _selectAreaWidget() {

   return  SizedBox(
      width: getWidth(context) * 1,

      child: DropdownSearch<String>(
        selectedItem:_selectArea.value?.area ?? "Select",
        items:
            (filter, infiniteScrollProps) =>
        _areaListRes != null
            ? _areaListRes!.data!
            .map((value) => value.area)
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
              hintText: "Search position...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),
        onChanged: (v) async {
          if (_areaListRes?.data != null) {
            final areaValue =
            _areaListRes!.data!
                .where((element) => element.area == v)
                .toList();
            if (areaValue.isNotEmpty) {
              _selectArea.value = areaValue.first;
              getDoctorListApi(
                selectedDepartment,
                _selectArea.value?.area ?? "",
              );
              Preferences.setAreaId(_selectArea.value!.area.toString());
              areaId = _selectArea.value?.area ?? "";
            }
          }
        },
      ),
    );
    return ValueListenableBuilder(
      valueListenable: _selectArea,
      builder: (context, value, child) {
        return SizedBox(
          width: (getWidth(context) / 2),
          child: CDropdownButton(
            borderRadius: BorderRadius.circular(5),
            value: _selectArea.value?.area ?? "",
            boaderColor: cblueColor,
            onChanged: (v) async {
              if (_areaListRes?.data != null) {
                final areaValue =
                    _areaListRes!.data!
                        .where((element) => element.area == v)
                        .toList();
                if (areaValue.isNotEmpty) {
                  _selectArea.value = areaValue.first;
                  getDoctorListApi(
                    selectedDepartment,
                    _selectArea.value?.area ?? "",
                  );
                  Preferences.setAreaId(_selectArea.value!.area.toString());
                  areaId = _selectArea.value?.area ?? "";
                }
              }
            },
            items:
                _areaListRes?.data
                    ?.map(
                      (e) => DropdownMenuItem(
                        value: e.area ?? "",
                        child: Text(
                          e.area ?? "",
                          style: TextStyles.getSubTita12(
                            textColor: cBlackColor,
                          ),
                        ),
                      ),
                    )
                    .toList() ??
                [],
            hintText: Text(
              'Select Area',
              style: TextStyles.getSubTita12(textColor: cBlackColor),
            ),
            hint: Text(''),
          ),
        );
      },
    );
  }

  String? doctorId;
  Widget _selectDoctorWidget() {
    return ValueListenableBuilder(
      valueListenable: _selectDoctor,
      builder: (context, value, child) {
        return SizedBox(
          width: (getWidth(context) / 2),
          child: CDropdownButton(
            borderRadius: BorderRadius.circular(5),
            value: _selectDoctor.value?.DRName ?? "",
            boaderColor: cblueColor,
            onChanged: (v) async {
              final doctorValue =
                  _doctorListRes?.data!
                      .where((element) => element.DRName == v)
                      .toList();
              print("doctorValue::::::::::::::::::$doctorValue");
              setState(() {
                _selectDoctor.value = doctorValue!.first;
                Preferences.setDoctorId(
                  _selectDoctor.value!.ClientId.toString(),
                );
                doctorId = _selectDoctor.value!.ClientId.toString();
              });
            },
            items:
                _doctorListRes?.data!
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.degree ?? "",
                        child: Text(
                          e.DRName ?? "",
                          style: TextStyles.getSubTita12(
                            textColor: cBlackColor,
                          ),
                        ),
                      ),
                    )
                    .toList(),
            hintText: Text(
              'Select Doctor',
              style: TextStyles.getSubTita12(textColor: cBlackColor),
            ),
            hint: Text(''),
          ),
        );
      },
    );
  }

  Widget _selectChemistWidget() {

    return  SizedBox(
      width: getWidth(context) * 1,

      child: DropdownSearch<String>(
        selectedItem:_selectChemist.value==null?"Select":_selectChemist.value!.Name??"Select",
        items:
            (filter, infiniteScrollProps) =>
            _doctorListRes != null
            ? _doctorListRes!.data!
            .map((value) => value.Name)
            .where(
              (typeName) =>
          typeName != null,
        )
            .cast<String>()
            .toList()
            : [""],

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
              hintText: "Search position...",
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
          log(">>>>>>>>>>>$v ${_doctorListRes!.data!.length}");
          log(">>>>>>>>>>>$v ${_doctorListRes!.data![0].Name}");

          final chemistValue =
          _doctorListRes?.data!
              .where((element) => element.Name == v)
              .toList();
          log(">>>>>>>>>>>aa ${json.encode(chemistValue!.first)}");
          setState(() {
            _selectChemist.value = chemistValue.first;
          });
        },
      ),
    );
    return ValueListenableBuilder(
      valueListenable: _selectChemist,
      builder: (context, value, child) {
        return SizedBox(
          width: (getWidth(context) / 2),
          child: CDropdownButton(
            borderRadius: BorderRadius.circular(5),
            value: _selectChemist.value?.Name ?? "",
            boaderColor: cblueColor,
            onChanged: (v) {
              log(">>>>>>>>>>>$v ${_doctorListRes!.data!.length}");
              log(">>>>>>>>>>>$v ${_doctorListRes!.data![0].Name}");

              final chemistValue =
                  _doctorListRes?.data!
                      .where((element) => element.Name == v)
                      .toList();
              log(">>>>>>>>>>>aa ${json.encode(chemistValue!.first)}");
              setState(() {
                _selectChemist.value = chemistValue.first;
              });
            },
            items:
                _doctorListRes?.data?.map((doctor) {
                  return DropdownMenuItem(
                    value: doctor.Name,
                    child: Text(
                      doctor.Name ?? '',
                      style: TextStyles.getSubTita12(textColor: cBlackColor),
                    ),
                  );
                }).toList() ??
                [],
            hintText: Text(
              'Select Name',
              style: TextStyles.getSubTita12(textColor: cBlackColor),
            ),
            hint: Text(''),
          ),
        );
      },
    );
  }

  void checkPermissions() async {
    PermissionStatus locationStatus = await Permission.location.status;
    PermissionStatus cemaraStatus = await Permission.camera.status;

    if (locationStatus.isDenied && cemaraStatus.isDenied) {
      requestPermissions();
    } else {
      requestPermissions();
    }
  }

  void requestPermissions() async {
    Map<Permission, PermissionStatus> permissionStatus =
        await [Permission.location, Permission.camera].request();

    if (permissionStatus[Permission.location]!.isGranted &&
        permissionStatus[Permission.camera]!.isGranted) {
      await getPresentLocation();
    } else if (permissionStatus[Permission.location]!.isDenied &&
        permissionStatus[Permission.camera]!.isDenied) {
      openAppSettings();
    } else if (permissionStatus[Permission.location]!.isPermanentlyDenied &&
        permissionStatus[Permission.camera]!.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  Future<void> getLocationPermission() async {
    final permissionStatus =
        await [Permission.location, Permission.camera].request();

    if (permissionStatus[Permission.camera]!.isGranted &&
        permissionStatus[Permission.location]!.isGranted) {
      await getPresentLocation();
    } else if (permissionStatus[Permission.camera]!.isDenied &&
        permissionStatus[Permission.camera]!.isDenied) {
    } else {
      openAppSettings();
    }
  }

  Future<void> getPresentLocation() async {
    print("getPresentLocation>> Start");
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );
      setState(() {
        _currentPosition = position;
      });

      if(position!.isMocked)
        {
          showErrorMessage(context, "Mock location not allow");
          return;
        }
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position!.latitude,
        position!.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks[0];
        String fullAddress =
            " ${placemark.name}  ${placemark.thoroughfare} ${placemark.subLocality} ${placemark.locality} ${placemark.administrativeArea} ${placemark.postalCode}, ${placemark.country}";
        setState(() {
          _address = fullAddress;
        });
      } else {}
    } catch (_) {}
  }

  getAreaListApi() async {
    try {
      final areaPayload = {"Rid": RId ?? "", "companyId": companyID ?? ""};
      final areaResponse = await Dio().post(
        Endpoints.AREA_LIST,
        data: areaPayload,
      );

      log("getAreaListApi>>>>>>>>>>>>${areaResponse.statusCode}");
      log("getAreaListApi>>>>>>>>>>>>${areaResponse.data}");
      final areaResult = AreaListRes.fromJson(areaResponse.data);
      _isLoading.value = false;
      setState(() {
        _areaListRes = areaResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error occured!!!");
    }
  }

  DoctorListRes? _doctorListRes;
  getDoctorListApi(dept, area) async {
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
        });
      }
    } catch (e) {
      print("doctorResponse$e");
    }
  }

  getDoctorListReload() async {
    try {
      final doctorPayload = {
        "Rid": RId ?? "",
        "Type": _getCheckInDataResnew!.data![0].type,
        "area": _getCheckInDataResnew!.data![0].areaId,
        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.GET_CLIENT_MASTER,
        data: doctorPayload,
      );

      print("getDoctorListReload${doctorResponse.data['result']}");
      print("getDoctorListReload--->${doctorResponse.data.toString()}");
      print("getDoctorListReload--->${json.encode(_getCheckInDataResnew)}");

      if (doctorResponse.data['result'] == true) {
        final doctorResult = DoctorListRes.fromJson(doctorResponse.data);
        setState(() {
          _doctorListRes = doctorResult;
          print(
            "getDoctorListReload--->${_doctorListRes!.data!.length.toString()}",
          );
          for (var x in _doctorListRes!.data!) {
            print(
              "getDoctorListReload name>> ${_getCheckInDataResnew!.data![0]} ${x.Name!}",
            );
            print(
              "getDoctorListReload name>> ${x.ClientId == _getCheckInDataResnew!.data![0].ClientId} ${x.Name!}",
            );
            if (x.ClientId == _getCheckInDataResnew!.data![0].ClientId) {
              setState(() {
                clienSelectedName = x.Name!;
              });
            }
          }
          print("getDoctorListReload--->$clienSelectedName");
        });
      }
    } catch (e) {
      print("doctorResponse $e");
    }
  }

  _openCameraAndCheckin() async {
   EasyLoading.show();
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(source: ImageSource.camera);



      if (image != null) {
        setState(() {
          _capturedImage = image;
          _isLoading.value == true;
        });
        await getPresentLocation();
        if (_getCheckInDataRes == null) {
          setState(() {
            checkInUserApi(_capturedImage, _currentPosition, true);
            _isLoading.value == true;

            // showSuccessMessage(context, "Check In Success");
          });
        }
        // else {
        //   // await
        //   setState(() {
        //     _checkedIn = false;
        //     checkOutUserApi(_capturedImage, _currentPosition);
        //     Get.toNamed(AppRoutes.btmNavigationScreen);
        //     showSuccessMessage(context, "Check Out Success");
        //   });
        // }
      }
    } catch (e) {
      EasyLoading.dismiss();
      log("Error while capturing image: $e");
      showErrorMessage(context, "Failed to capture image.");
    }
  }

  _directCheckIn() async {
    try {
      EasyLoading.show();
      setState(() {
        _isLoading.value == true;
      });
      await getPresentLocation();
      if (_getCheckInDataRes == null) {
        setState(() {
          checkInUserApi(_capturedImage, _currentPosition, false);
          _isLoading.value == true;

          // showSuccessMessage(context, "Check In Success");
        });
      }
    } catch (e) {
      EasyLoading.dismiss();
    }
  }

  _convertImageToBase64ss(XFile? image) async {
    if (image == null) return null;

    try {
      final bytes = await File(image.path).readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print("Error encoding image to Base64: $e");
      return null;
    }
  }

  Future<String?> _convertImageToBase64(File? image) async {
    if (image == null) return null;

    try {
      log("_convertImageToBase64 ${image.path}");
      final List<int> bytes = await image.openRead().fold<List<int>>([], (buffer, data) {
        buffer.addAll(data);
        return buffer;
      });
      return base64Encode(bytes);
    } catch (e) {
      log("Error encoding image to Base64 using stream: $e");
      return null;
    }
  }




    checkInUserApi(XFile? selectImage, Position? position, bool isSelfee) async {
    setState((){
      ischeckInLogin=true;
    });
    _isLoading2.value == true;
    log("checkInUserApi*>>>>>>>>Start}");
    log("checkInUserApi>>>>>>>>Start$selectImage");
    log("checkInUserApi>>>>>>>>Start$position");
    log("checkInUserApi>>>>>>>>Start${_selectChemist.value!.Name}");
    String? base64Image = "";
    if (isSelfee) {
  //    base64Image = await _convertImageToBase64(File(selectImage!.path));
     // EasyLoading.dismiss();
      if (selectImage != null) {
        final bytes = await File(selectImage.path).readAsBytes();

        // ✅ Proper Base64 Encoding
         String base64Image = base64Encode(bytes);

        // If you're sending it as data URL (for web or preview)
        base64Image = 'data:image/jpeg;base64,$base64Image';

        print('Base64 String: $base64Image');
      } else {
        print('No image selected.');
      }

    }



    try {
      final checkInPayload = {
        'Type': _selectOrg.value!.type.toString(),
        'RId': RId ?? "",
        'latitude': position?.latitude.toString() ?? "",
        'longitude': position?.longitude.toString() ?? "",
        'Address': address ?? "",
        'clientid': _selectChemist.value!.ClientId.toString(),
        'areaid': _selectArea.value?.areaId ?? "",
        'checkin_image': base64Image ?? "",
        'companyId': companyID ?? "",
      };
      MultipartFile? file;
      if(isSelfee)
        {
          if (selectImage != null){
            File image= File(selectImage.path);
             file =await MultipartFile.fromFile(image.path, filename: image.uri.pathSegments.last);
          }
        }



      FormData  formData = FormData.fromMap({
      'Type': _selectOrg.value!.type.toString(),
      'RId': RId ?? "",
      'latitude': position?.latitude.toString() ?? "",
      'longitude': position?.longitude.toString() ?? "",
      'Address': address ?? "",
      'clientid': _selectChemist.value!.ClientId.toString(),
      'areaid': _selectArea.value?.areaId ?? "",
      'checkin_image':file,
      'companyId': companyID ?? "",
      });




      log("checkInUserApi*>>>>>>>>$checkInPayload");
      var dio = Dio();
      var headers = {'Content-Type': 'application/x-www-form-urlencoded'};
      Response checkInResponse = await dio.request(
        'http://raviestaps-002-site18.gtempurl.com/app/checkin/',
        options: Options(method: 'POST', headers: headers),
        data: formData,
       // data: checkInPayload,
      );
      final checkInResult = SubmitCheckInDataRes.fromJson(checkInResponse.data);

      print(checkInResult);
      if ((checkInResponse.statusCode == 200 ||
          checkInResponse.statusCode == 201)) {
        print("checkInResponse------->22$checkInResponse $base64Image  <<<<");
        log("Payload >>>>>>>>>>>> $base64Image");

        showSuccessMessage(context, checkInResult.message ?? "");
        getCheckInDataApi();
      }
      setState((){
        ischeckInLogin=false;
      });
      _isLoading2.value == false;
      EasyLoading.dismiss();

    } catch (e) {
      EasyLoading.dismiss();
      setState((){
        ischeckInLogin=false;
      });
      showErrorMessage(context, "Error occured while checking in. $e");
      print(e);
    }
    _isLoading2.value == false;
  }

  checkOutUserApi(XFile? selectImage, Position? position) async {
    _isLoading2.value = true;
    // final String? base64Image = await _convertImageToBase64(selectImage);

    try {
      final checkOutPayload = {
        "latitude": position?.latitude.toString() ?? "",
        "longitude": position?.longitude.toString() ?? "",
        "Address": address,
        "RId": RId ?? "",
        "doctorid": _selectDoctor.value?.ClientId ?? "",
        "areaid": _selectArea.value?.areaId ?? "",
        "Type": getDepartmentValue(),
        "checkout_image": selectImage?.name ?? "",
        "companyId": companyID ?? "",
        "checkout": 1,
      };

      log("checkOutUserApi>>>>>>>>>>>>>>>>>$checkOutPayload");
      print(checkOutPayload);
      Response checkOutResponse = await Dio().post(
        Endpoints.SEND_CHECKOUT,
        data: checkOutPayload,
      );
      final checkOutResult = SubmitCheckInDataRes.fromJson(
        checkOutResponse.data,
      );
      _isLoading2.value = false;
      print(checkOutResponse);
      print(checkOutResult);
      print("checkOutResponse------->$checkOutResponse");
      if (checkOutResult.result == "success" &&
          (checkOutResponse.statusCode == 200 ||
              checkOutResponse.statusCode == 201)) {
        showSuccessMessage(context, "Check-out successful!");
        gett.Get.toNamed(AppRoutes.btmNavigationScreen);
      }
    } catch (e) {
      showErrorMessage(context, "Error occured while checking out.$e");
    }
  }

  getCheckInDataApi() async {
    _isLoading2.value = true;

    try {
      final checkInPayload = {"RId": RId ?? '', "companyId": companyID ?? ""};

      Response checkInResponse = await Dio().post(
        Endpoints.GET_CHECKIN,
        data: checkInPayload,
      );

      print(" fetching check-in data:${checkInResponse.statusCode} ");
      print(" fetching check-in data:${checkInResponse.data} ");

      final checkInResult = GetCheckInDataRes.fromJson(checkInResponse.data);
      print(" fetching check-in data:${checkInResult.data![0].areaId} ");
      print(" fetching check-in data:${checkInResult.data![0].ClientId} ");
      setState(() {
        _getCheckInDataRes = checkInResult;
        _getCheckInDataResnew = checkInResult;
        _checkedIn = checkInResult != null;
        getDoctorListApi(selectedDepartment, id);
        print("fetching doctor data$id");
        getDoctorListReload();
      });
    } catch (e) {
      _isLoading2.value = false;
      print("Error fetching check-in data: 2 $e");
    }
  }



  getClockin() async {
   // try {


      EasyLoading.show();
      DateTime now = DateTime.now();
      String formattedDate = DateFormat('dd/MM/yyyy').format(now);


      await getPresentLocation();

      final payload = {
        'RId': RId,
        'latitude': _currentPosition!.latitude.toString(),
        'longitude': _currentPosition!.longitude.toString(),
        'Address': _address,
        'currentdate': formattedDate,
        'companyId': companyID
      };

      StaticStatring.RID=RId!;
      StaticStatring.companyID=companyID!;

      Response checkInResponse = await Dio().post(
        Endpoints.IN_ATTENDANCE,
        data: payload,
      );

      final data = jsonDecode(json.encode(checkInResponse.data));

      if(data["result"].toString()=="false")
        {
          print(" getClockin:${data["message"]} ");

          showErrorMessage(context, data["message"]);

        }
      else
        {
          service.startService();
          isClockIn = true;
        }
     //GGGGGGGGGG service.startService();
      isClockIn = true;
      print(" getClockin:${checkInResponse.statusCode} ");
      print(" getClockin:${checkInResponse.data} ");


      getStatus();

      EasyLoading.dismiss();



    // } catch (e) {
    //   EasyLoading.dismiss();
    //   _isLoading2.value = false;
    //   print("Error fetching check-in data: 3 $e");
    // }
  }
  getClockOut() async {
    try {
      EasyLoading.show();
      DateTime now = DateTime.now();
      String formattedDate = DateFormat('dd/MM/yyyy').format(now);


      await getPresentLocation();

      final payload = {
        'RId': RId,
        'latitude': _currentPosition!.latitude.toString(),
        'longitude': _currentPosition!.longitude.toString(),
        'Address': _address,
        'currentdate': formattedDate,
        'companyId': companyID
      };

      Response checkInResponse = await Dio().post(
        Endpoints.Out_Attendance,
        data: payload,
      );
      print(" getClockOut:${checkInResponse.statusCode} ");
      print(" getClockOut:${checkInResponse.data} ");
      getStatus();
    service.invoke('stopService');

      EasyLoading.dismiss();


    } catch (e) {
      EasyLoading.dismiss();
      _isLoading2.value = false;
      print("Error fetching check-in data:4  $e");
    }
  }

  doctorList() async {
    try {
      final doctorPayload = {
        "city": id,
        "Type": type,
        "Rid": RId,
        "companyId": companyID,
      };

      final doctorResponse = await Dio().post(
        Endpoints.GET_DOCTOR_MASTER,
        data: doctorPayload,
      );
      print("print doctorPayload------>$doctorPayload");
      print("print doctorResponse------>$doctorResponse");

      if (doctorResponse.statusCode == 200) {
        final doctorResult = DoctorListRes.fromJson(doctorResponse.data);
        setState(() {
          _doctorListRes = doctorResult;
        });
      }
    } catch (e) {
      print(e);
    }
  }


  getCompletePaln(String planID) async {
    try {
      EasyLoading.show();


      final payload = {

        "planId": planID ?? "",
        "RId": RId ?? "",
        "companyId": companyID ?? "",
      };

      Response doctorResponse = await Dio().post(
        Endpoints.COMPLETE_PLAN,
        data: payload,
      );

      print("getCompletePaln${doctorResponse.data['result']}");
      print("getCompletePaln--->${doctorResponse.data.toString()}");

      if (doctorResponse.data['result'] == true) {
        showSuccessMessage(context, "Plan Now Completed");
        fetchDailyActivities();
      }
      EasyLoading.dismiss();
    } catch (e) {
      EasyLoading.dismiss();
      print("getCompletePaln$e");
    }
  }


  @override
  void initState() {
    getCheckInDataApi();
    getAreaListApi();
    getTypeListApi();
    checkPermissions();
    fetchDailyActivities().then((value){

    });
    super.initState();
    _loadData();
    getStatus();
  }

  String clockinTime="00:00";
  String clockoutTime = "00:00";

  Future<void> _loadData() async {
    setState(() {
      _isLoadingdaily = true;
    });

    try {
      List<DailyActivity> activity = await fetchDailyActivities();
      setState(() {
        activity = activity;
      });
    } catch (e) {
      print("Error fetching activities: $e");
    } finally {
      setState(() {
        _isLoadingdaily = false;
      });
    }
  }

  Future<void> _deletePlan(int planId, int companyId) async {
    bool? confirmDelete = await _confirmDelete(context, planId, companyId);
    if (confirmDelete == true) {
      await deletePlan(planId, companyId.toString());
      _loadData(); // Refresh the list after deletion
    }
  }

  GetTypeRes? _getTypeRes;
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
      showErrorMessage(context, "Error fetching client types!");
    }
  }
}

class DailyActivity {
  final int planId;
  final String type;
  final String areaname;
  final String name;
  final String year;
  final String month;
  final String day;
  final String remark;
  final String planDate;
  final int rid;
  final String currentDate;
  final int companyId;
  final int IsCompleted;
  final int EditRequest;
  final int IsApproved;

  DailyActivity({
    required this.planId,
    required this.type,
    required this.areaname,
    required this.name,
    required this.year,
    required this.month,
    required this.day,
    required this.remark,
    required this.planDate,
    required this.rid,
    required this.currentDate,
    required this.IsCompleted,
    required this.EditRequest,
    required this.IsApproved,
    required this.companyId,
  });

  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      planId: json['planId'] ?? 0,
      type: json['type']?.toString() ?? '',
      areaname: json['areaname']?.toString() ?? '',
      name: json['Name']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      month: json['month']?.toString() ?? '',
      day: json['day']?.toString() ?? '',
      remark: json['remark']?.toString() ?? '',
      planDate: json['Plandate']?.toString() ?? '',
      rid: json['Rid'] ?? 0,
      currentDate: json['currentdate']?.toString() ?? '',
      companyId: json['companyId'] ?? 0,
      IsCompleted: json['IsCompleted'] ?? 0,
      EditRequest: json['EditRequest'] ?? 0,
      IsApproved:json['IsApproved'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'planId': planId,
      'type': type,
      'areaname': areaname,
      'Name': name,
      'year': year,
      'month': month,
      'day': day,
      'remark': remark,
      'Plandate': planDate,
      'Rid': rid,
      'currentdate': currentDate,
      'companyId': companyId,
    };
  }
}

class DeletePlanRequest {
  final int planId;
  final int companyId;

  DeletePlanRequest({required this.planId, required this.companyId});

  Map<String, dynamic> toJson() {
    return {"planId": planId, "companyId": companyId};
  }
}

class DeletePlanResponse {
  final bool result;
  final String message;

  DeletePlanResponse({required this.result, required this.message});

  factory DeletePlanResponse.fromJson(Map<String, dynamic> json) {
    return DeletePlanResponse(result: json["result"], message: json["message"]);
  }
}


class MyHomeDialog{
  static alertShow(BuildContext context,String message,Function click) {
    return
      showDialog(
          useSafeArea: true,
          barrierDismissible: false,
          context: context,
          builder: (context) => Center(
            child:AlertDialog(
                insetPadding: EdgeInsets.all(15),
                buttonPadding: EdgeInsets.all(15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.0))),
                title: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Alert",
                        style: TextStyles.getHeadline28(
                            fontSize: 20, textColor: cBlackColor),
                      ),
                    ),
                    vGap(15),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                    vGap(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        vGap(2.h),
                        CButton(
                            border: Border.all(color: cblueColor),
                            height: 40,
                            width: getWidth(context) / 4,
                            color: cWhiteColor,
                            borderRadius: 25,
                            text: Text(
                              CStrings.cancel,
                              style: TextStyle(
                                  color: cblueColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.normal),
                            ),
                            onPressed: () async {
                              Navigator.pop(context);
                            }),
                        hGap(10),
                        CButton(
                          border: Border.all(color: cblueColor),
                          color: cWhiteColor,
                          height: 40,
                          width: getWidth(context) / 4,
                          borderRadius: 25,
                          text: Text(
                            CStrings.ok,
                            style: TextStyle(
                                color: cblueColor,
                                fontSize: 15,
                                fontWeight: FontWeight.normal),
                          ),
                          onPressed: () async {
                            click();
                          },
                        ),
                      ],
                    ),
                  ],
                )),
          ));


  }

}
