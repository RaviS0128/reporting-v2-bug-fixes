import 'dart:developer';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:permission_handler/permission_handler.dart';
import '../../components/cButton.dart';
import '../../components/cTextFormFeild.dart';
import '../../components/is_loading_widget.dart';
import '../../components/withOut_star_text_widget.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/reporting_login_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: getWidth(context),
        // height: getHeight(context),
        decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(
                ImageConstants.bgImagePng,
              ),
              fit: BoxFit.cover),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                vGap((getHeight(context) / 10)),
                _attendanceText(),
                _loginWidget(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _attendanceText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            "Reporting",
            style:
                TextStyles.getSubTital24(textColor: cWhiteColor, fontSize: 30),
          ),
          hGap(5),
          Text(
            "+",
            style: TextStyles.getHeadline36(
              textColor: cRedColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loginWidget(BuildContext context) {
    return Container(
      width: getWidth(context),
      decoration: BoxDecoration(
        color: cPrimeryColor2,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32), topRight: Radius.circular(32)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  child: Image.asset(
                ImageConstants.loginLogoPng,
                scale: 3,
              )),
            ),
            Text(
              CStrings.login,
              style: TextStyles.getHeadline28(),
            ),
            vGap(20),
            CWithoutStarTextWidget(
              text: CStrings.userId,
            ),
            vGap(5),
            userIdWidget(),
            vGap(5),
            CWithoutStarTextWidget(
              text: CStrings.password,
            ),
            vGap(5),
            passwordWidget(),
            vGap(5),
            CWithoutStarTextWidget(
              text: "Company ID",
            ),
            companyWidget(),
            _forgotPassword(),
            vGap(10),
            _loginBtn(),
            vGap((getHeight(context) / 10 * 1.2) - 30),
          ],
        ),
      ),
    );
  }

  Widget userIdWidget() {
    return CTextFormField(
      controller: _userController,
      keyboardType: TextInputType.emailAddress,
      hintText: CStrings.userId,
      validator: (v) {
        if (v!.isEmpty) {
          return CStrings.pleaseEnterUserId;
        }
        return null;
      },
    );
  }

  bool isobsecure=true;

  Widget passwordWidget() {
    return CTextFormField(
      controller: _passwordController,
      keyboardType: TextInputType.emailAddress,
      obsecureText: isobsecure,
      suffixIcon:InkWell(
          onTap: (){
            isobsecure = !isobsecure;
            setState(() {

            });
          },
          child: Icon(isobsecure?Icons.visibility_off:Icons.visibility)),
      hintText: CStrings.password,

      validator: (v) {
        if (v!.isEmpty) {
          return CStrings.pleaseEnterPassword;
        }
        return null;
      },
    );
  }

  Widget _forgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: CButton(
        height: 40,
        contentPadding: EdgeInsets.all(0),
        onPressed: () {
          Get.toNamed(AppRoutes.forgotPasswordScreen);
        },
        color: Colors.transparent,
        text: Text(
          CStrings.forgotPassword,
          textAlign: TextAlign.end,
          style: TextStyles.getSubTital20(
              fontSize: 15, fontWeight: FontWeight.w400, textColor: cblueColor),
        ),
      ),
    );
  }

  Widget companyWidget() {
    return CTextFormField(
      controller: _companyController,
      keyboardType: TextInputType.text,
      hintText: "Company ID",
      validator: (v) {
        if (v!.isEmpty) {
          return "Please enter company ID";
        }
        return null;
      },
    );
  }

  Widget _loginBtn() {
    return ValueListenableBuilder(
        valueListenable: _isLoading,
        builder: (context, value, child) {
          return Center(
            child: CButton(
                image: DecorationImage(
                    image: AssetImage(
                      ImageConstants.bgImagePng,
                    ),
                    fit: BoxFit.cover),
                width: getWidth(context) / 1.2,
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    await dataFromLoginApi(context);
                  }
                },
                text: _isLoading.value
                    ? IsLoadingWidget()
                    : Text(
                        CStrings.login,
                        style: TextStyles.getSubTital20(),
                      )),
          );
        });
  }
  Future<String?> getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // Unique ID for iOS
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.id; // Unique ID for Android
    }
    return null;
  }
// location permisson
  void checkPermissions() async {
    PermissionStatus locationStatus = await Permission.location.status;
    PermissionStatus cemaraStatus = await Permission.camera.status;

    if (locationStatus.isDenied && cemaraStatus.isDenied) {
      // Permissions are already granted, proceed with log-related functionality.
      requestPermissions();
    } else {
      // Permissions are not granted, you can request them.
      requestPermissions();
    }
  }

  void requestPermissions() async {
    Map<Permission, PermissionStatus> permissionStatus = await [
      Permission.location,
      Permission.camera,
    ].request();

    if (permissionStatus[Permission.location]!.isGranted &&
        permissionStatus[Permission.camera]!.isGranted) {
    } else if (permissionStatus[Permission.location]!.isDenied &&
        permissionStatus[Permission.camera]!.isDenied) {
      openAppSettings();
    } else if (permissionStatus[Permission.location]!.isPermanentlyDenied &&
        permissionStatus[Permission.camera]!.isPermanentlyDenied) {
      // Permissions are denied or permanently denied.
      // You can show an error message or guide the user to enable permissions in settings.
      openAppSettings();
    }
  }

  dataFromLoginApi(BuildContext context) async {
    _isLoading.value = true;
    try {



      await getDeviceId().then((value){
        log("getDeviceId>>>>>>>>>>$value");
      });

      final loginPayload = {
        "userid": _userController.text,
        "userpwd": _passwordController.text,
        "CompanyCode": _companyController.text,
      };

      Response loginResponse = await Dio().post(
        Endpoints.LOGIN,
        data: loginPayload,
      );
      print(loginResponse);

      final loginResult = ReportingLoginRes.fromJson(loginResponse.data);
      _isLoading.value = false;

      if (loginResult.message == "Success") {
        if (loginResult.data != null && loginResult.data!.isNotEmpty) {
          // Define the valid_till date
          String validTillString = loginResult.data![0].validTill.toString();
          DateTime validTillDate = DateTime.parse(validTillString);

          // Get the current date
          DateTime currentDate = DateTime.now();

          // Check if the current date is past the valid_till date
          if (currentDate.isAfter(validTillDate)) {
            print("The date has expired.");

            showMessage(context, "Validity Expire, Please contact to Administrator");
            return;
          }



          Get.toNamed(
            AppRoutes.btmNavigationScreen,
          );
          showSuccessMessage(context, "User Successfully Logged");
          Preferences.setRId(loginResult.data![0].rId.toString());
          Preferences.setUserName(_userController.text);
          Preferences.setName(loginResult.data?[0].name ?? "");
          Preferences.setCompanyID(loginResult.data![0].companyId.toString());
          Preferences.setHqId(loginResult.data![0].hQid.toString());
          Preferences.setPhone(loginResult.data![0].contactNo.toString());
          Preferences.setAddress(loginResult.data![0].address.toString());
          Preferences.setHqName(loginResult.data![0].hQ ?? "");
          Preferences.setEmail(loginResult.data![0].email ?? "");
          Preferences.setDesignation(loginResult.data![0].desigination ?? "");
          Preferences.setPost(loginResult.data![0].post ?? "");
          Preferences.setQualification(loginResult.data![0].qulification ?? "");
          Preferences.setDOB(loginResult.data![0].regDate ?? "");
          Preferences.setSelfee(loginResult.data![0].IsSelfee.toString());
          Preferences.setVlaidateTill(loginResult.data![0].validTill.toString());
          Preferences.setCompanyLevel(loginResult.data![0].CompanyLevel.toString());
          Preferences.setloginID(loginResult.data![0].loginId.toString());


          _userController.clear();
          _passwordController.clear();
        } else {
          showErrorMessage(context, "Login data is empty.");
        }
      } else {
        showErrorMessage(context, "Login failed.");
      }
    } on DioException catch (_) {
      showErrorMessage(context, "Error occurred!!!");
      _isLoading.value = false;
    }
  }

  @override
  void initState() {
    checkPermissions();
    super.initState();
  }
}
