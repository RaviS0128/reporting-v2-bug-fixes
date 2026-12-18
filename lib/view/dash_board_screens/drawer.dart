// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reportingplush/view/rsm_screens/add_plan.dart';
import 'package:reportingplush/view/rsm_screens/view_plan.dart';
import 'package:sizer/sizer.dart';

import '../../components/cButton.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../modals/res/employee_details_res.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class DrawerPage extends StatelessWidget {
  DrawerPage({super.key});
  EmployeeDetailsRes? _employeeDetailsRes;
  final hQ = Preferences.getHqName();
  final name = Preferences.getName();
  final post = Preferences.getPost();
  final email = Preferences.getEmail();
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        // padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              name ?? '',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            accountEmail: Text(
              email ?? "",
              style: TextStyle(color: Colors.white),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundImage: _employeeDetailsRes?.data?.first.profileImage !=
                      null
                  ? NetworkImage(_employeeDetailsRes!.data!.first.profileImage!)
                  : AssetImage(ImageConstants.empoyeeIconPng) as ImageProvider,
            ),
            decoration: BoxDecoration(
              color: cblueColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Master',
              style: TextStyles.getSubTita16(fontWeight: FontWeight.w600),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.person_add,
              color: cblueColor,
            ),
            title: Text(
              'Add Client',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.addClientScreen);
            },
          ),
          // ListTile(
          //   leading: Icon(
          //     Icons.home_work_outlined,
          //     color: cblueColor,
          //   ),
          //   title: Text(
          //     'Add Chemist',
          //     style: TextStyles.getSubTita14(
          //         fontWeight: FontWeight.w600, textColor: cBlackColor),
          //   ),
          //   onTap: () {
          //     Get.back();

          //     Get.toNamed(AppRoutes.addChemistScreen);
          //   },
          // ),
          ListTile(
            leading: Icon(
              Icons.person,
              color: cblueColor,
            ),
            title: Text(
              'My Clients',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.myClientsScreen);
            },
          ),
          // ListTile(
          //   leading: Icon(
          //     Icons.home_work_sharp,
          //     color: cblueColor,
          //   ),
          //   title: Text(
          //     'My Chemist',
          //     style: TextStyles.getSubTita14(
          //         fontWeight: FontWeight.w600, textColor: cBlackColor),
          //   ),
          //   onTap: () {
          //     Get.back();

          //     Get.toNamed(AppRoutes.myChemistScreen);
          //   },
          // ),
          Divider(
            color: cGrayColor,
            thickness: 0.3,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'DCR',
              style: TextStyles.getSubTita16(fontWeight: FontWeight.w600),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.note,
              color: cblueColor,
            ),
            title: Text(
              'Reports',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.reportScreen);
              // Implement logout logic
            },
          ),
          ListTile(
            leading: Icon(
              Icons.note_add_outlined,
              color: cblueColor,
            ),
            title: Text(
              'Missed Reports',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(
                  AppRoutes.missedReportsScreen); // Implement logout logic
            },
          ),
          Divider(
            color: cGrayColor,
            thickness: 0.3,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Plan',
              style: TextStyles.getSubTita16(fontWeight: FontWeight.w600),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.bike_scooter_rounded,
              color: cblueColor,
            ),
            title: Text(
              'Add Plan',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.to(AddPlanScreen(plan: null,));
             // Get.toNamed(AppRoutes.plansTourScreen);
            },
          ),
          ListTile(
            leading: Icon(
              Icons.note_add_outlined,
              color: cblueColor,
            ),
            title: Text(
              'View Plan',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();
              Get.to(ViewPlanScreen());
              //Get.toNamed(AppRoutes.tourReportScreen);
            },
          ),


     /*     Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Tour',
              style: TextStyles.getSubTita16(fontWeight: FontWeight.w600),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.bike_scooter_rounded,
              color: cblueColor,
            ),
            title: Text(
              'Plan Tour',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.plansTourScreen);
            },
          ),
          ListTile(
            leading: Icon(
              Icons.note_add_outlined,
              color: cblueColor,
            ),
            title: Text(
              'Tour Report',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.tourReportScreen);
            },
          ),*/
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Expence',
              style: TextStyles.getSubTita16(fontWeight: FontWeight.w600),
            ),
          ),
          Divider(
            color: cGrayColor,
            thickness: 0.3,
          ),
          ListTile(
            leading: Icon(
              Icons.currency_rupee,
              color: cblueColor,
            ),
            title: Text(
              'Add Expence',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.addExpenceScreen);
            },
          ),
          ListTile(
            leading: Icon(
              Icons.note_add_outlined,
              color: cblueColor,
            ),
            title: Text(
              'Expence Report',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.expenseReportScreen);
            },
          ),
          Divider(
            color: cGrayColor,
            thickness: 0.3,
          ),
          ListTile(
            leading: Icon(
              Icons.lock_clock,
              color: cblueColor,
            ),
            title: Text(
              'Leave Application',
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();

              Get.toNamed(AppRoutes.leaveApplicationScreen);
            },
          ),
          ListTile(
            leading: Icon(
              Icons.logout,
              color: cblueColor,
            ),
            title: Text(
              "Logout",
              style: TextStyles.getSubTita14(
                  fontWeight: FontWeight.w600, textColor: cBlackColor),
            ),
            onTap: () {
              Get.back();
              showDialog(
                  useSafeArea: true,
                  barrierDismissible: false,
                  context: context,
                  builder: (context) => Center(
                        child: _alortBox(context),
                      ));
            },
          ),
        ],
      ),
    );
  }

  Widget _alortBox(BuildContext context) {
    return AlertDialog(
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
                CStrings.logout,
                style: TextStyles.getHeadline28(
                    fontSize: 20, textColor: cBlackColor),
              ),
            ),
            vGap(15),
            Text(
              "Are you sure want to logout?",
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
                      Get.back();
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
                    await dataClear();
                    Get.back();
                  },
                ),
              ],
            ),
          ],
        ));
  }

  Future<void> dataClear() async {
    await Preferences.clearRId();
    await Get.offAllNamed(AppRoutes.loginScreen);
  }
}
