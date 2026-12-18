// ignore_for_file: unused_field

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../components/cButton.dart';
import '../../components/cDropDown.dart';
import '../../components/cTextFormFeild.dart';
import '../../constants/cColors.dart';
import '../../modals/reporting_res/add_area_res.dart';
import '../../modals/reporting_res/add_chemist_res.dart';
import '../../modals/reporting_res/area_list_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class AddChemistScreen extends StatefulWidget {
  const AddChemistScreen({super.key});

  @override
  State<AddChemistScreen> createState() => _AddChemistScreenState();
}

class _AddChemistScreenState extends State<AddChemistScreen> {
  final TextEditingController _chemistnameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firmController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final _keyForm = GlobalKey<FormState>();
  final TextEditingController _addAreaController = TextEditingController();
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final HqId = Preferences.getHqId();
  final _AreaKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cblueColor,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          "Add Chemist",
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.navigate_before,
              color: cWhiteColor,
              size: 40,
            )),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
            color: cWhiteColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30), topRight: Radius.circular(30))),
        child: SingleChildScrollView(
          child: Form(
            key: _keyForm,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Chemist Name')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.text,
                  hintText: 'Enter chemist Name',
                  controller: _chemistnameController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter chemist Name';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.phone,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Mobile No.')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.phone,
                  hintText: "Enter Mobile No",
                  controller: _mobileController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter Mobile Number';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.email,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Email Address')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.emailAddress,
                  hintText: "Enter Email Address",
                  controller: _emailController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter email';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.location_city,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Firm Name')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.name,
                  hintText: "Enter Firm Name",
                  controller: _firmController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter fire name';
                    }
                    return null;
                  },
                ),
                vGap(10),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.place,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Area')
                  ],
                ),
                vGap(5),
                Row(
                  children: [
                    _selectAreaWidget(),
                    Flexible(
                        child: IconButton(
                            color: cblueColor,
                            onPressed: () {
                              showDialog(
                                  useSafeArea: true,
                                  barrierDismissible: false,
                                  context: context,
                                  builder: (context) => Center(
                                        child: _alortBox(context),
                                      ));
                            },
                            icon: Icon(Icons.add)))
                  ],
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('Address')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  maxLines: 2,
                  // readOnly: true,
                  hintText: "Enter Address",
                  suffixIcon: _isLoadingLocation
                      ? SizedBox(
                          height: 10,
                          width: 10,
                          child: CircularProgressIndicator(
                            strokeWidth: 0.8,
                          ),
                        )
                      : InkWell(
                          onTap: _getCurrentLocation,
                          child: Icon(Icons.my_location)),
                  controller: _addressController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter address';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.home_work,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('City')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.streetAddress,
                  hintText: "Enter City ",
                  controller: _cityController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter city';
                    }
                    return null;
                  },
                ),
                vGap(10),
                Row(
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      color: cblueColor,
                    ),
                    hGap(5),
                    Text('State')
                  ],
                ),
                vGap(5),
                CTextFormField(
                  keyboardType: TextInputType.text,
                  hintText: "Enter State",
                  controller: _stateController,
                  validator: (v) {
                    if (v!.isEmpty) {
                      return 'Please enter state';
                    }
                    return null;
                  },
                ),
                vGap(10),
                SizedBox(
                  width: getWidth(context),
                  child: CButton(
                      onPressed: () async {
                        if (_keyForm.currentState!.validate()) {
                          _keyForm.currentState!.save();
                          if (_selectArea.value?.area == null) {
                            showErrorMessage(context, 'Please select area');
                          } else {
                            await addChemistApi();
                          }
                        }
                      },
                      color: cblueColor,
                      text: Text(
                        "ADD CHEMIST",
                        style: TextStyles.getSubTita16(textColor: cWhiteColor),
                      )),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isLoadingLocation = false;
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _addressController.text =
              "${place.street},${place.name},  ${place.subLocality}, ${place.postalCode}";
          _cityController.text = place.locality ?? '';
          _stateController.text = place.administrativeArea ?? '';
        });
      }
    } catch (e) {
      print(e);
      Get.snackbar("Error", "Could not fetch location.");
    }

    setState(() {
      _isLoadingLocation = false;
    });
  }

  addChemistApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    try {
      final addChemistPayload = {
        "Rid": RId ?? "",
        "status": "1",
        "chemistname": _chemistnameController.text,
        "FirmName": _firmController.text,
        "MobileNo": _mobileController.text,
        "EmailId": _emailController.text,
        "Address": _addressController.text,
        "City": _cityController.text,
        "Area": _selectArea.value?.area ?? "",
        "State": _stateController.text,
        "companyId": companyID ?? ""
      };
      print(addChemistPayload);
      Response addchemistResponse =
          await Dio().post(Endpoints.ADD_CHEMIST, data: addChemistPayload);
      final addChemistResult = AddChemistRes.fromJson(addchemistResponse.data);
      _isLoading.value = false;
      print(addchemistResponse);
      print(addChemistResult);
      if (addChemistResult.message == "success" &&
          (addchemistResponse.statusCode == 200 ||
              addchemistResponse.statusCode == 201)) {
        showSuccessMessage(context, "Chemist successfully Added !!");
        Get.toNamed(AppRoutes.btmNavigationScreen);
      }
    } catch (e) {
      showErrorMessage(context, "$e");
      _isLoading.value = false;
    }
  }

  AreaListRes? _listRes;
  getAreaListApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();

    try {
      final areaPayload = {"Rid": RId ?? "", "companyId": companyID ?? ""};
      Response areaResponse = await Dio().post(
        Endpoints.AREA_LIST,
        data: areaPayload,
      );
      print(areaResponse);
      print(areaPayload);
      final areaResult = AreaListRes.fromJson(areaResponse.data);
      _isLoading.value = false;
      setState(() {
        _listRes = areaResult;
      });
    } catch (e) {
      _isLoading.value = true;
      showErrorMessage(context, "Error occured!!!");
    }
  }

  final ValueNotifier<AreaData?> _selectArea = ValueNotifier(null);

  Widget _selectAreaWidget() {
// Replace with your static default month

    return ValueListenableBuilder(
        valueListenable: _selectArea,
        builder: (context, value, child) {
          return SizedBox(
            width: (getWidth(context) / 1.3),
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(5),
              value: _selectArea.value?.area ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final areaValue = _listRes?.data!
                    .where((element) => element.area == v)
                    .toList();
                _selectArea.value = areaValue!.first;
              },
              items: _listRes?.data!
                  .map((e) => DropdownMenuItem(
                        value: e.area ?? "",
                        child: Text(
                          e.area ?? "",
                          style:
                              TextStyles.getSubTita12(textColor: cBlackColor),
                        ),
                      ))
                  .toList(),
              hintText: Text(
                'Select Area',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }

  Widget _alortBox(BuildContext context) {
    return AlertDialog(
        insetPadding: EdgeInsets.all(15),
        buttonPadding: EdgeInsets.all(15),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0))),
        title: Form(
          key: _AreaKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Add Area",
                  style: TextStyles.getHeadline28(
                      fontSize: 20, textColor: cBlackColor),
                ),
              ),
              vGap(15),
              CTextFormField(
              keyboardType: TextInputType.streetAddress,
                controller: _addAreaController,
                hintText: "Enter Area Name",
                validator: (v) {
                  if (v!.isEmpty) {
                    return 'Please enter Area.';
                  }
                  return null;
                },
              ),
              vGap(20),
              CButton(
                  border: Border.all(color: cblueColor),
                  height: 45,
                  width: getWidth(context) / 3.9,
                  color: cblueColor,
                  borderRadius: 10.0,
                  text: Text(
                    "ADD",
                    style: TextStyle(
                        color: cWhiteColor,
                        fontSize: 15,
                        fontWeight: FontWeight.normal),
                  ),
                  onPressed: () async {
                    if (_AreaKey.currentState!.validate()) {
                      await addAreaApi();
                    }
                  }),
            ],
          ),
        ));
  }

  AddAreaRes? _addAreaRes;
  addAreaApi() async {
    try {
      final addAreaPayload = {
        "Rid": RId ?? '',
        "HQid": HqId ?? "",
        "Area": _addAreaController.text,
        "companyId": companyID ?? ""
      };
      Response addAreaResponse = await Dio().post(
        Endpoints.ADD_AREA,
        data: addAreaPayload,
      );
      final deleteResult = AddAreaRes.fromJson(addAreaResponse.data);
      if (deleteResult.message == "success") {
        showSuccessMessage(context, "Area successfully Added!");
        Get.toNamed(AppRoutes.btmNavigationScreen);
      } else {
        showErrorMessage(context, deleteResult.message ?? "");
      }
      setState(() {
        _addAreaRes = deleteResult;
      });
    } catch (e) {
      showErrorMessage(context, "$e");
    }
  }

  @override
  void initState() {
    super.initState();
    getAreaListApi();
  }
}

class ChemistMapScreen extends StatefulWidget {
  final LatLng initialLocation;

  const ChemistMapScreen({super.key, required this.initialLocation});

  @override
  _ChemistMapScreenState createState() => _ChemistMapScreenState();
}

class _ChemistMapScreenState extends State<ChemistMapScreen> {
  LatLng? _pickedLocation;
  late GoogleMapController _mapController;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();

    _getAddressFromLatLng(widget.initialLocation);
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks[0];
      setState(() {
        _currentAddress =
            "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
      });
    } catch (e) {
      setState(() {
        _currentAddress = "Address not available";
      });
    }
  }

  void _selectLocation(LatLng position) {
    setState(() {
      _pickedLocation = position;
    });
    _getAddressFromLatLng(
        position); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          'Select Location',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        leading: IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.arrow_back,
              color: cWhiteColor,
            )),
        centerTitle: true,
      ),
      body: Stack(
        alignment: AlignmentDirectional.topCenter,
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.initialLocation,
              zoom: 16,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: _selectLocation,
            markers: _pickedLocation == null
                ? {}
                : {
                    Marker(
                      markerId: MarkerId('pickedLocation'),
                      position: _pickedLocation!,
                    ),
                  },
          ),
          if (_currentAddress != null)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              height: 100,
              decoration: BoxDecoration(color: cWhiteColor),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Location:',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _currentAddress!,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
        ],
      ),
    );
  }
}
