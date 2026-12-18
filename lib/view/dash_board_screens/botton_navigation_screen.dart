import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reportingplush/view/dash_board_screens/work_log_screen.dart';
import 'package:reportingplush/view/rsm_screens/view_plan.dart';
import '../../../resourses/text_styles.dart';
import '../../../utils/display_utils.dart';
import '../../components/cButton.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import 'attandance_screen.dart';
import 'home_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  final int? tabIndexId;

  const BottomNavigationScreen({super.key, this.tabIndexId});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int tabIndexs = 0;

  final List<Widget> _widgetOptions = const [
    HomeScreen(),
    AttandenceScreen(),
    ViewPlanScreen(), //ApplyLeavesScreen
    WorkLogScreen(),
  ];

  @override
  void initState() {
    super.initState();
    checkBottomIndex();
  }

  void checkBottomIndex() {
    setState(() {
      tabIndexs = widget.tabIndexId ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (!didPop) {
            willpopAlert(context);
          }
        },
        child: _widgetOptions[tabIndexs],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabIndexs,
        onTap: (index) {
          setState(() {
            tabIndexs = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue.shade600,
        unselectedItemColor: Colors.grey.shade600,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: TextStyle(fontSize: 11),
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              ImageConstants.homeIconSvg,
              colorFilter: ColorFilter.mode(
                  tabIndexs == 0 ? Colors.blue.shade600 : Colors.grey.shade600,
                  BlendMode.srcIn),
              height: 24,
            ),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              ImageConstants.attendanceIconSvg,
              colorFilter: ColorFilter.mode(
                  tabIndexs == 1 ? Colors.blue.shade600 : Colors.grey.shade600,
                  BlendMode.srcIn),
              height: 24,
            ),
            label: "Roll Call",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              ImageConstants.leavesIconSvg,
              colorFilter: ColorFilter.mode(
                  tabIndexs == 2 ? Colors.blue.shade600 : Colors.grey.shade600,
                  BlendMode.srcIn),
              height: 24,
            ),
            label: "View Plan",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              ImageConstants.workLogIconSvg,
              colorFilter: ColorFilter.mode(
                  tabIndexs == 3 ? Colors.blue.shade600 : Colors.grey.shade600,
                  BlendMode.srcIn),
              height: 24,
            ),
            label: "Work Logs",
          ),
        ],
      ),
    );
  }

  static Future<bool> willpopAlert(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: EdgeInsets.all(15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
          ),
          title: Text(
            CStrings.exit,
            style: TextStyles.getHeadline28(
              fontSize: 20,
              textColor: cBlackColor,
            ),
          ),
          content: Text(
            CStrings.areYouSureWant,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            CButton(
              border: Border.all(color: cblueColor),
              borderColor: cblueColor,
              color: cWhiteColor,
              height: 35,
              width: getWidth(context) / 4,
              borderRadius: 25,
              text: Text(
                CStrings.cancel,
                style: TextStyle(
                  color: cblueColor,
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            CButton(
              border: Border.all(color: cblueColor),
              borderColor: cblueColor,
              color: cWhiteColor,
              height: 35,
              width: getWidth(context) / 4,
              borderRadius: 25,
              text: Text(
                CStrings.ok,
                style: TextStyle(
                  color: cblueColor,
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                ),
              ),
              onPressed: () {
                SystemChannels.platform.invokeMethod('SystemNavigator.pop');
              },
            ),
          ],
        );
      },
    ).then((value) => false);
  }
}
