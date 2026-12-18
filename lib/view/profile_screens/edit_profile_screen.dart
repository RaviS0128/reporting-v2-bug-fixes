import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Response, MultipartFile, FormData;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../components/cButton.dart';
import '../../components/cTextFormFeild.dart';
import '../../components/custom_shape.dart';
import '../../components/is_loading_widget.dart';
import '../../components/progress_indicater_widget.dart';
import '../../components/withOut_star_text_widget.dart';
import '../../constants/cColors.dart';
import '../../constants/cStrings.dart';
import '../../constants/image_constants.dart';
import '../../modals/reporting_res/edit_profile_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';
import '../../utils/reg_exp.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qualificationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  // ImageUploadingRes? _imageUploadingRes;
  XFile? imageFile;
  String? userPref;
  String? name = Preferences.getName();
  String? mobile = Preferences.getPhone();
  String? address = Preferences.getAddress();
  String? email = Preferences.getEmail();
  final RId = Preferences.getRId();
  final Dob = Preferences.getDOB();
  final qualification = Preferences.getQualification();
  final companyId = Preferences.getCompanyID();


  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2050),
    );
    if (selectedDate != null) {
      try {
        // Format date to MM/dd/yyyy
        String formattedDate = DateFormat('MM/dd/yyyy').format(selectedDate);
        controller.text = formattedDate;
      } catch (e) {
        print("Error formatting date: $e");
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: titleWidget(),
        leading: backButtonWidget(),
        centerTitle: true,
        toolbarHeight: 90,
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(ImageConstants.bgImagePng),
                  fit: BoxFit.cover)),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    vGap(10),
                    profileWidget(context),
                    divider(),
                    profileItems(context),
                    vGap(25),
                    saveChangesBtn(context),
                    //  vGap((getHeight(context) / 10 * 1.5) - 20),
                  ],
                ),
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
      ),
    );
  }

  Widget backButtonWidget() {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: InkWell(
          onTap: () {
            Get.back();
          },
          child: CircleAvatar(
              backgroundColor: cPrimeryColor2,
              child: SvgPicture.asset(
                ImageConstants.arrowBackIconSvg,
              ))),
    );
  }

  Widget titleWidget() {
    return Text(
      CStrings.editProfile,
      style: TextStyles.getSubTital20(
          textColor: cWhiteColor, fontWeight: FontWeight.w500),
    );
  }

  Widget profileWidget(BuildContext context) {
    return Column(
      children: [
        vGap(20),
        Stack(clipBehavior: Clip.none, children: [
          imageFile != null
              ? CircleAvatar(
            radius: getWidth(context) / 4.8,
            backgroundImage: FileImage(File(imageFile?.path ?? "")),
            backgroundColor: cBgColor2,
          )
              : CachedNetworkImage(
            imageUrl: '',
            imageBuilder: (context, imageProvider) {
              return Container(
                width: getWidth(context) / 2.2,
                height: (getHeight(context) / 6 * 1.2) - 10,
                decoration: BoxDecoration(
                  color: cRedColor,
                  shape: BoxShape.circle,
                  image: DecorationImage(
                      image: imageProvider, fit: BoxFit.cover),
                ),
              );
            },
            progressIndicatorBuilder: (context, url, downloadProgress) =>
                CProgressIndicaterWidget(),
            errorWidget: (context, url, error) => CircleAvatar(
              radius: getWidth(context) / 4.8,
              backgroundImage: AssetImage(ImageConstants.empoyeeIconPng),
            ),
          ),
          Positioned(
              right: 11,
              bottom: 3,
              child: InkWell(
                onTap: () {
                  _bottomSheet(context);
                },
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: cWhiteColor,
                  child: CircleAvatar(
                      radius: 18,
                      backgroundColor: cblueColor,
                      child: SvgPicture.asset(
                        ImageConstants.cemaraIconSvg,
                        width: 25,
                      )),
                ),
              ))
        ])
      ],
    );
  }

  void _bottomSheet(context) {
    showModalBottomSheet(
        useSafeArea: true,
        backgroundColor: cWhiteColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
          ),
        ),
        context: context,
        builder: (BuildContext bc) {
          return SizedBox(
            height: 200,
            width: getWidth(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  vGap(10),
                  Container(
                    height: 8,
                    width: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: cBgColor2,
                    ),
                  ),
                  vGap(10),
                  Text(
                    CStrings.uploadImage,
                    style: TextStyles.getSubTital20(textColor: cblueColor),
                  ),
                  vGap(40),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          selectImage(ImageSource.camera);
                          Get.back();
                        },
                        child: Row(
                          children: [
                            Icon(Icons.camera_alt),
                            hGap(10),
                            Text(
                              CStrings.chooseCamera,
                              style: TextStyles.getSubTita16(
                                  textColor: cBlackColor),
                            ),
                          ],
                        ),
                      ),
                      vGap(10),
                      InkWell(
                          onTap: () {
                            selectImage(ImageSource.gallery);

                            Get.back();
                          },
                          child: Row(
                            children: [
                              Icon(Icons.image),
                              hGap(10),
                              Text(
                                CStrings.chooseFromGallery,
                                style: TextStyles.getSubTita16(
                                    textColor: cBlackColor),
                              ),
                            ],
                          )),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
  }

  void selectImage(ImageSource source) async {
    try {
      XFile? pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 10,
      );
      if (pickedFile != null) {
        setState(() {
          imageFile = pickedFile;
          // dataFromImageUploadingApi(pickedFile);
        });
      }
    } on DioException catch (_) {}
  }

  Widget saveChangesBtn(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: _isLoading,
        builder: (context, value, child) {
          return CButton(
            image: DecorationImage(
                image: AssetImage(
                  ImageConstants.bgImagePng,
                ),
                fit: BoxFit.cover),
            width: getWidth(context) / 1.2,
            text: _isLoading.value
                ? IsLoadingWidget()
                : Text(
              CStrings.saveChanges,
              style: TextStyles.getSubTital20(),
            ),
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                await dataFromEditProfileApi();
              }
            },
          );
        });
  }

  Widget divider() {
    return Divider(
      color: cGrayColor,
      endIndent: 10,
      indent: 10,
    );
  }

  Widget profileItems(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        vGap(10),
        CWithoutStarTextWidget(
          text: CStrings.name,
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.name,
          controller: _nameController,
          validator: (v) {
            if (v!.isEmpty) {
              return CStrings.pleaseEnterName;
            }
            return null;
          },
          hintText: CStrings.name,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp("[A-Z,a-z ,.]*"))
          ],
        ),
        vGap(10),
        CWithoutStarTextWidget(
          text: CStrings.mobileNumber,
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(

          controller: _phoneController,
          keyboardType: TextInputType.number,
          validator: (v) {
            if (v!.isEmpty) {
              return CStrings.pleaseEnterMobileNumber;
            } else if (!checkNumberValidation(v)) {
              return CStrings.pleaseEnterValidMobileNumber;
            }
            return null;
          },
          hintText: CStrings.mobileNumber,
        ),
        vGap(10),
        CWithoutStarTextWidget(
          text: "Email",
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.emailAddress,
          controller: _emailController,
          validator: (v) {
            if (v!.isEmpty) {
              return CStrings.pleaseEnterEmail;
            }
            return null;
          },
          hintText: CStrings.designation,
        ),
        vGap(10),
        CWithoutStarTextWidget(
          text: "Address",
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.streetAddress,
          controller: _addressController,
          validator: (v) {
            if (v!.isEmpty) {
              return "Please enter address";
            }
            return null;
          },
          hintText: "Address",
        ),
        CWithoutStarTextWidget(
          text: "D.O.B",
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.text,
          readOnly: true,
          controller: _dobController,
          onTap: () => _selectDate(context, _dobController),
          validator: (v) {
            if (v!.isEmpty) {
              return "Please enter D.O.B";
            }
            return null;
          },
          hintText: "D.O.B",
        ),
        CWithoutStarTextWidget(
          text: "Qualification",
          style: TextStyles.getSubTita14(textColor: cBlackColor),
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.text,
          controller: _qualificationController,
          validator: (v) {
            if (v!.isEmpty) {
              return "Please enter Qualification";
            }
            return null;
          },
          hintText: "Qualification",
        ),
      ],
    );
  }

//apis  calling -------------- - ----------------------- ------------------ ------------
// edit profile api
  Future<void> dataFromEditProfileApi() async {
    _isLoading.value = true;

    try {
      final DateFormat inputFormat = DateFormat('MM/dd/yyyy');
      final DateFormat outputFormat = DateFormat('MM/dd/yyyy');

      // Parse and format the date
      String formattedDob = _dobController.text.isNotEmpty
          ? outputFormat.format(inputFormat.parse(_dobController.text))
          : "";

      final editPayload = {
        "Rid": RId ?? "",
        "Name": _nameController.text,
        "MobileNo": _phoneController.text,
        "Email": _emailController.text,
        "Address": _addressController.text,
        "Dob": formattedDob,
        "Qualification": _qualificationController.text,
        "companyId": companyId ?? ""
      };

      print("editPayload::::::::::::::::::::::");
      Response fileResponse = await Dio().post(
        Endpoints.EDIT_PROFILE,
        data: editPayload,
      );
      print(fileResponse);

      final fileResult = ReportingEditProfileRes.fromJson(fileResponse.data);
      _isLoading.value = false;

      if (fileResult.message == "success" &&
          (fileResponse.statusCode == 200 || fileResponse.statusCode == 201)) {
        Preferences.setName(_nameController.text);
        Preferences.setPhone(_phoneController.text);
        Preferences.setEmail(_emailController.text);
        Preferences.setAddress(_addressController.text);
        Preferences.setDOB(_dobController.text);
        Preferences.setQualification(_qualificationController.text);
        showSuccessMessage(context, "Profile updated successfully!!!");
        Get.toNamed(AppRoutes.btmNavigationScreen);
      } else {
        showErrorMessage(context, "Error occurred while updating profile.");
      }
    } catch (e) {
      print("Error: $e");
      showErrorMessage(context, "Error occurred!!!");
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  void initState() {
    getProfileDate();
    // checkPermissions();
    super.initState();
  }

  void getProfileDate() {
    setState(() {
      _nameController.text = name ?? '';
      _emailController.text = email ?? '';
      _phoneController.text = mobile ?? '';
      _addressController.text = address ?? "";
      _qualificationController.text = qualification ?? "";

      // Fix: Correctly parse and format the date
      if (Dob != null && Dob!.isNotEmpty) {
        try {
          // Parse the MM/DD/YYYY format safely
          DateTime parsedDate = DateFormat('dd/MM/yyyy').parse(Dob!);
          _dobController.text = DateFormat('dd/MM/yyyy').format(parsedDate);
        } catch (e) {
          _dobController.text = "";
        }
      } else {
        _dobController.text = "";
      }
    });
  }
}
