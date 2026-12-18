import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import '../../components/cDropDown.dart';
import '../../components/custom_shape.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../modals/GetAttResponse/get_attendance_report.dart';
import '../../modals/res/attandance_history_res.dart';
import '../../modals/res/get_month_res.dart';
import '../../modals/res/get_year_res.dart';
import '../../modals/res/months_list.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';




class AttandenceScreen extends StatefulWidget {
  const AttandenceScreen({super.key});

  @override
  State<AttandenceScreen> createState() => _AttandenceScreenState();
}

class _AttandenceScreenState extends State<AttandenceScreen> {
  AttandanceHistoryRes? _historyRes;
  final ValueNotifier<bool?> _isLoading = ValueNotifier(false);
  List yearsList = [
    "2020",
    "2021",
    "2022",
    '2023',
    '2024',
  ];
  List<Month> months = [
    Month("1", 'Jan'),
    Month("2", 'Feb'),
    Month("3", 'Mar'),
    Month("4", 'Apr'),
    Month('5', 'May'),
    Month("6", 'June'),
    Month("7", 'July'),
    Month("8", 'Aug'),
    Month("9", 'Sep'),
    Month("10", 'Oct'),
    Month("11", 'Nov'),
    Month('12', 'Dec'),
  ];
  final rId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final ValueNotifier<yearListData?> selectyear = ValueNotifier(null);
  final ValueNotifier<monthListData?> selectmonth = ValueNotifier(null);

  GetYearRes? _yearlistRes; // Corrected type
  Future<void> getYearListApi() async {
    _isLoading.value = true;
    try {
      Response yearResponse = await Dio().post(Endpoints.GET_YEAR_LISTS);
      final yearResult = GetYearRes.fromJson(yearResponse.data);
      setState(() {
        _yearlistRes = yearResult;

      });
    } catch (e) {
      Text("Error fetching years!",style: TextStyle(color: Colors.red));
    } finally {
      _isLoading.value = false;
    }
  }

  GetMonthRes? _monthlistRes; // Corrected type
  Future<void> getMonthListApi() async {
    _isLoading.value = true;
    try {
      Response monthResponse = await Dio().post(Endpoints.GET_MONTHS_LISTS);
      final monthResult = GetMonthRes.fromJson(monthResponse.data);
      setState(() {
        _monthlistRes = monthResult;
      });
    } catch (e) {
      Text("Error fetching years!", style: TextStyle(color: Colors.red));
    } finally {
      _isLoading.value = false;
    }
  }




  List<AtendenceReport> listAttendance = [];
  getAttendanceReport() async {
    setState((){
      setState((){
        listAttendance.clear();
      });
    });
    log(">>>>>>>>>>>>>getAttendanceReport");
    EasyLoading.show();
    try {
      final payload = {
        'Rid':rId,
        'companyId': companyID,
        'month': selectmonth.value!.MId!,
        'year': selectyear.value!.YId!,
      };
      Response response = await Dio().post(
        Endpoints.GET_Att_Report,
        data: payload,
      );
      print(" getStatus:${response.statusCode} ");
      print(" GET_Att_Report:${response.data} ");
      final result = json.decode(response.toString());

      log(">>>>>>>>>>>>>getAttendanceReport$payload");
      print(" getStatus>>>>>>>>>>>>>>:${result["message"]} ");

      if(result["message"]=="success")
        {
          GetAttendanceReport report =  GetAttendanceReport.fromJson(response.data);
          listAttendance= report.data;
        }
      setState((){});
      EasyLoading.dismiss();


    } catch (e) {
      EasyLoading.dismiss();

      print("Error fetching check-in data: $e");
    }
  }



  @override
  void initState() {
    //dataFromAttandanceHistoryList();
    getYearListApi();
    getMonthListApi();
    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: titleWidget(),
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 100,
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
          Positioned(
            top: 10,
            left: 1,
            right: 1,
            child:
            chooseCalender(),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                vGap(80),
                _attandanceList(),
              ],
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

  Widget titleWidget() {
    return Text(
      CStrings.attendance,
      style: TextStyles.getSubTital20(),
    );
  }

  Widget _attandanceList() {
    return listAttendance.isEmpty
        ? Center(
      child: Image.asset(
        ImageConstants.noDataFoundPng,
        height: getHeight(context) / 3,
      ),
    )
        : ListView.separated(
          separatorBuilder: (context, index) => Divider(
            thickness: 1,
          ),
          itemCount: listAttendance.length,
          shrinkWrap: true,
          primary: false,
          itemBuilder: (context, index) {
            final attandace = listAttendance[index];
            String clockinTIme = listAttendance[index].clockintime.toString();
            String clockOutTime = listAttendance[index].clockouttime.toString();
            DateTime clockIn = DateTime.parse(clockinTIme);
            DateTime clockOut = DateTime.parse(clockOutTime);
            String shoClockInTime = DateFormat('hh:mm a').format(clockIn);
            String showClockOutTim = DateFormat('hh:mm a').format(clockOut);

            print(">>>>>>>>>>>${clockIn.day}");

            return Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: Card(
                color: Colors.white,
                child: Container(
                  padding: EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                  
                           Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Flexible(
                            flex: 1,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 20),
                              decoration: BoxDecoration(
                                  image: DecorationImage(
                                      image: AssetImage(
                                        ImageConstants.bgImagePng,
                                      ),
                                      fit: BoxFit.cover),
                                  color: cblueColor,
                                  borderRadius:
                                  BorderRadius.circular(16)),
                              child: Text("${clockIn.day} ${attandace.month}" ,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyles.getSubTita12(
                                      textColor: cWhiteColor)),
                            ),
                          ),
                          Column(
                            children: [
                              Text(CStrings.clockIn,
                                  style: TextStyles.getSubTita13(
                                      textColor: cGrayColor)),
                              vGap(5),
                              Text(shoClockInTime,
                                  style: TextStyles.getSubTita10(
                                      textColor:
                                           cBlackColor,
                  
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                          Column(
                            children: [
                              Text(CStrings.clockOut,
                                  style: TextStyles.getSubTita13(
                                      textColor: cGrayColor)),
                              vGap(5),
                              Text( showClockOutTim,
                                  style: TextStyles.getSubTita10(
                                      textColor: cOrangeColor,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                          Column(
                            children: [
                              Text("Working overs",
                                  style: TextStyles.getSubTita13(
                                      textColor: cGrayColor)),
                              vGap(5),
                              Text(attandace.workinghour,
                                  style: TextStyles.getSubTita10(
                                      textColor:
                                           cOrangeColor,
                  
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
  }

  Widget chooseCalender() {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(child: _selectMonthWidget())
            ,
            hGap(10),
            Expanded(child: _selectYearWidget())
            ,
          ],
        ),
      );
  }

  Widget _selectYearWidget() {
    return ValueListenableBuilder(
      valueListenable: selectyear,
      builder: (context, value, child) {
        return SizedBox(
          width: (getWidth(context) / 1.0),
          child: CDropdownButton(
            borderRadius: BorderRadius.circular(5),
            // Show selected 'Year' instead of 'YId'
            value: selectyear.value?.Year ?? "",
            boaderColor: cTextfeildBdrColor,
            onChanged: (v) async {
              final selectedValue = _yearlistRes?.data!
                  .firstWhere((element) => element.YId == v, orElse: () => yearListData());
              selectyear.value = selectedValue!;
              if (selectedValue.YId != null && selectedValue.YId != "") {
                selectyear.value = selectedValue;
                getAttendanceReport();
              }
            },
            items: _yearlistRes?.data!
                .map((e) => DropdownMenuItem(
              value: e.YId ?? "", // Use YId as value but show Year
              child: Text(
                e.Year ?? "", // Display Year
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
            ))
                .toList(),
            hintText: Text(
              'Select Year',
              style: TextStyles.getSubTita12(textColor: cBlackColor),
            ),
            hint: Text(''),
          ),
        );
      },
    );
  }


  Widget _selectMonthWidget() {
    return ValueListenableBuilder(
      valueListenable: selectmonth,
      builder: (context, value, child) {
        return SizedBox(
          width: getWidth(context) / 1.0,
          child: CDropdownButton(
            borderRadius: BorderRadius.circular(6),
            boaderColor: cTextfeildBdrColor,

            // Show selected 'Month' instead of 'MId'
            value: selectmonth.value?.Month ?? "",
            onChanged: (v) async {
              final selectedValue = _monthlistRes?.data!
                  .firstWhere((element) => element.MId == v, orElse: () => monthListData());
              selectmonth.value = selectedValue!;
              if (selectedValue.MId != null) {
                selectmonth.value = selectedValue;

              }
            },
            items: _monthlistRes?.data!
                .map((e) => DropdownMenuItem(
              value: e.MId ?? "", // Use MId as value but show Month
              child: Text(
                e.Month ?? "", // Display Month
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
            ))
                .toList(),
            hintText: Text(
              'Select Month',
              style: TextStyles.getSubTita12(textColor: cBlackColor),
            ),
            hint: Text(''),
          ),
        );
      },
    );
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }
//apis calling  ------------------------ --------- --------------------- ------------------------------------

//attandanceHistory Api
//   dataFromAttandanceHistoryList() async {
//     _isLoading.value = true;
//     final userName = Preferences.getUserName();
//     String yearString = _dateTime.year.toString();
//     try {
//       final attandacePayload = {
//         "attendanceHistory": true,
//         "username": "El1904",
//         "month": _selectmonth.value == null
//             ? _dateTime.month
//             : _selectmonth.value?.id,
//         "year": _selectYear.value ?? yearString,
//       };
//
//       final _header = {
//         'Ver': ApiServices.apiVer,
//         "ApiKey": ApiServices.apiKey,
//       };
//
//       Response attandanceResponse = await Dio().post(ApiServices.baseUrl,
//           data: attandacePayload, options: Options(headers: _header));
//       final attandanceResult =
//       AttandanceHistoryRes.fromJson(attandanceResponse.data);
//       _isLoading.value = false;
//       setState(() {
//         _historyRes = attandanceResult;
//       });
//     } catch (_) {
//       showErrorMessage(context, "Error occured!!!");
//     }
//   }


}



