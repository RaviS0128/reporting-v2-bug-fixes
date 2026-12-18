// ignore_for_file: unused_field

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../../components/cButton.dart';
import '../../components/cDropDown.dart';
import '../../components/cTextFormFeild.dart';
import '../../components/is_loading_widget.dart';
import '../../constants/cColors.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_place/google_place.dart';

import '../../modals/reporting_res/add_area_res.dart';
import '../../modals/reporting_res/add_doctor_res.dart';
import '../../modals/reporting_res/area_list_res.dart';
import '../../modals/reporting_res/get_city_res.dart';
import '../../modals/reporting_res/get_country_res.dart';
import '../../modals/reporting_res/get_state_res.dart';
import '../../modals/reporting_res/get_type_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';

class AddClients extends StatefulWidget {
  const AddClients({super.key});

  @override
  State<AddClients> createState() => _AddClientsState();
}

class _AddClientsState extends State<AddClients> {
  final TextEditingController _docnameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _qualificationController = TextEditingController();
  final TextEditingController _specialistController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  late GooglePlace googlePlace;
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final TextEditingController _addAreaController = TextEditingController();
  final RId = Preferences.getRId();
  final companyID = Preferences.getCompanyID();
  final HqId = Preferences.getHqId();
  final _AreaKey = GlobalKey<FormState>();

  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final _keyForm = GlobalKey<FormState>();

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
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

  bool _isLoadingLocation = false;

  Future<void> _getCurrentLocation_OLD() async {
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
              "${place.street},${place.name},  ${place.subLocality}, ${place.locality},${place.administrativeArea}";
          _cityController.text = place.locality ?? '';
          _stateController.text = place.administrativeArea ?? '';
          _countryController.text = place.country ?? '';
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


  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Extract latitude and longitude
      double latitude = position.latitude;
      double longitude = position.longitude;

      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        setState(() {
          _addressController.text =
          "${place.street}, ${place.name}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}";
          _cityController.text = place.locality ?? '';
          _stateController.text = place.administrativeArea ?? '';
          _countryController.text = place.country ?? '';

          // Store latitude and longitude
          _latitudeController.text = latitude.toString();
          _longitudeController.text = longitude.toString();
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cblueColor,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          "Add Client",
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
        margin: EdgeInsets.symmetric(vertical: 0),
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
                vGap(10),
                _selectTypeWidget(),
                vGap(10),
                _clientName(),
                vGap(10),
                _mobileNumber(),
                vGap(10),
                _emailfield(),
                vGap(10),
                _organizationField(),
                vGap(10),
                _addAddressWidget(context),
                vGap(10),
                _addressWidget(),
                vGap(10),
                vGap(10),
                _countryWidget(),
                vGap(10),
                _stateWidget(),
                vGap(10),
                _cityWidget(),
                vGap(10),
                _addClientButton(context)
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _addClientButton(BuildContext context) {
    return SizedBox(
      width: getWidth(context),
      child: CButton(
          onPressed: () async {
            if (_keyForm.currentState!.validate()) {
              _keyForm.currentState!.save();
              if (_selectArea.value?.area == null) {
                showErrorMessage(context, 'Please select area');
              } else {
                await addClientApi();
              }
            }
          },
          color: cblueColor,
          text: _isLoading.value
              ? IsLoadingWidget()
              : Text(
                  "ADD CLIENT",
                  style: TextStyles.getSubTita16(textColor: cWhiteColor),
                )),
    );
  }

  Widget _addAddressWidget(BuildContext context) {
    return Column(
      children: [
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
      ],
    );
  }

  Column _addressWidget() {
    return Column(
      children: [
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
          hintText: "Enter Address",
          readOnly: true,
          suffixIcon: _isLoadingLocation
              ? SizedBox(
                  height: 10,
                  width: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 0.8,
                  ),
                )
              : InkWell(
                  onTap: _getCurrentLocation, child: Icon(Icons.my_location)),
          controller: _addressController,
          validator: (v) {
            if (v!.isEmpty) {
              return 'Please enter address';
            }
            return null;
          },
        ),
      ],
    );
  }

  Column _cityWidget() {
    return Column(
      children: [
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
        _selectCityWidget(),
      ],
    );
  }

  Column _stateWidget() {
    return Column(
      children: [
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
        vGap(10),
        _selectStateWidget(),
      ],
    );
  }

  Column _countryWidget() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.flag,
              color: cblueColor,
            ),
            hGap(5),
            Text('Country')
          ],
        ),
        vGap(10),
        _selectCountryWidget(),

      ],
    );
  }
Widget _organizationField() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.local_hospital_rounded,
              color: cblueColor,
            ),
            hGap(5),
            Text('Organization Name')
          ],
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.name,
          hintText: "Enter Organization Name",
          controller: _organizationController,
          // validator: (v) {
          //   if (v == null || v.isEmpty) {
          //     return 'Please enter Organization name';
          //   }
          //   return null;
          // },
        ),
      ],
    );
  }

  Widget _emailfield() {
    return Column(
      children: [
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
          hintText: "Enter Email Address",
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
     /*     validator: (v) {
            if (v == null || v.isEmpty) {
              return 'Please enter email';
            } else if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}").hasMatch(v)) {
              return 'Please enter a valid email address';
            }
            return null;
          },*/
        ),
      ],
    );
  }

  Column _mobileNumber() {
    return Column(
      children: [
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
          hintText: "Enter Mobile No",
          controller: _mobileController,
          keyboardType: TextInputType.phone,
          validator: (v) {
            if (v == null || v.isEmpty) {
              return 'Please enter mobile number';
            } else if (!RegExp(r"^\d{10}").hasMatch(v)) {
              return 'Please enter a valid 10-digit mobile number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Column _clientName() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.person,
              color: cblueColor,
            ),
            hGap(5),
            Text('Clients Name')
          ],
        ),
        vGap(5),
        CTextFormField(
          keyboardType: TextInputType.name,
          hintText: 'Enter Client Name',
          controller: _docnameController,
          validator: (v) {
            if (v == null || v.isEmpty) {
              return 'Please enter Client name';
            }
            return null;
          },
        ),
      ],
    );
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
                  if (v == null || v.isEmpty) {
                    return 'Please enter Area.';
                  }
                  return null;
                },
              ),
              vGap(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CButton(
                      border: Border.all(color: cblueColor),
                      height: 45,
                      width: getWidth(context) / 3.9,
                      color: cblueColor,
                      borderRadius: 10.0,
                      text: Text(
                        "CANCEL",
                        style: TextStyle(
                            color: cWhiteColor,
                            fontSize: 15,
                            fontWeight: FontWeight.normal),
                      ),
                      onPressed: () async {
                        Get.back();
                      }),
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



  AreaListRes? _listRes;
  getAreaListApi() async {
    _isLoading.value = true;
    final RId = Preferences.getRId();
    print("RId::::::::::$RId");
    try {
      final areaPayload = {"Rid": RId ?? "", "companyId": companyID ?? ""};
      Response areaResponse = await Dio().post(
        Endpoints.AREA_LIST,
        data: areaPayload,
      );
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
                if (_listRes?.data != null) {
                  final areaValue = _listRes!.data!
                      .where((element) => element.area == v)
                      .toList();
                  if (areaValue.isNotEmpty) {
                    _selectArea.value = areaValue.first;
                  }
                }
              },
              items: _listRes?.data?.map((e) => DropdownMenuItem(
                value: e.area ?? "",
                child: Text(
                  e.area ?? "",
                  style: TextStyles.getSubTita12(textColor: cBlackColor),
                ),
              )).toList() ?? [],
              hintText: Text(
                'Select Area',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ),
              hint: Text(''),
            ),
          );
        });
  }

  GetTypeRes? _getTypeRes;
  getTypeListApi() async {
    _isLoading.value = true;

    try {
      final typePayload = {"companyId": companyID ?? ""};
      Response typeResponse = await Dio().post(
        Endpoints.GET_TYPE,
        data: typePayload,
      );
      print(typeResponse);
      print(typePayload);
      final typeResult = GetTypeRes.fromJson(typeResponse.data);
      _isLoading.value = false;
      setState(() {
        _getTypeRes = typeResult;
      });
    } catch (e) {
      _isLoading.value = true;
      showErrorMessage(context, "Error occured!!!");
    }
  }

  GetCountryRes? _getCountryRes;
  getCountryListApi() async {
    _isLoading.value = true;

    try {
      Response countryResponse = await Dio().post(
        Endpoints.GET_COUNTRY,
      );
      // print(countryResponse);
      final countryResult = GetCountryRes.fromJson(countryResponse.data);
      _isLoading.value = false;
      setState(() {
        _getCountryRes = countryResult;
      });
    } catch (e) {
      _isLoading.value = true;
      showErrorMessage(context, "Error occured!!!");
    }
  }

  GetCityRes? _getCityRes;
  getCityListApi(stateId) async {
    try {
      final cityPayload = {"StateId": stateId ?? ""};
      Response cityResponse = await Dio().post(
        Endpoints.GET_CITY,
        data: cityPayload,
      );
      // print(cityResponse);
      // print(cityPayload);
      final cityResult = GetCityRes.fromJson(cityResponse.data);
      setState(() {
        _getCityRes = cityResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error occured!!!");
    }
  }

  final ValueNotifier<typeListData?> _selectOrg = ValueNotifier(null);

  Widget _selectTypeWidget() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.home_work_outlined,
              color: cblueColor,
            ),
            hGap(5),
            Text('Client Type')
          ],
        ),
        vGap(10),
        ValueListenableBuilder(
            valueListenable: _selectOrg,
            builder: (context, value, child) {
              return SizedBox(
                child: CDropdownButton(
                  borderRadius: BorderRadius.circular(8),
                  value: _selectOrg.value?.typeName ?? "",
                  // boaderColor: cTextfeildBdrColor,
                  onChanged: (v) async {
                    final typeValue = _getTypeRes?.data!
                        .where((element) => element.typeName == v)
                        .toList();
                    _selectOrg.value = typeValue!.first;
                  },
                  items: _getTypeRes?.data!
                      .map((e) => DropdownMenuItem(
                            value: e.typeName ?? "",
                            child: Text(
                              e.typeName ?? "",
                              style: TextStyles.getSubTita12(
                                  textColor: cBlackColor),
                            ),
                          ))
                      .toList(),
                  hintText: Text(
                    'Select Type',
                    style: TextStyles.getSubTita12(textColor: cBlackColor),
                  ), hint: Text(''),
                ),
              );
            }),
      ],
    );
  }

  final ValueNotifier<countryListData?> _selectCountry = ValueNotifier(null);

  Widget _selectCountryWidget() {
    return ValueListenableBuilder(
        valueListenable: _selectCountry,
        builder: (context, value, child) {
          return SizedBox(
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(8),
              value: _selectCountry.value?.country ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final countryValue = _getCountryRes?.data!
                    .where((element) => element.country == v)
                    .toList();
                _selectCountry.value = countryValue!.first;
                await getStateListApi(_selectCountry.value?.countryId ?? "");
              },
              items: _getCountryRes?.data!
                  .map((e) => DropdownMenuItem(
                        value: e.country ?? "",
                        child: Text(
                          e.country ?? "",
                          style:
                              TextStyles.getSubTita12(textColor: cBlackColor),
                        ),
                      ))
                  .toList(),
              hintText: Text(
                'Select Country',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }

  GetStateRes? _getStateRes;
  getStateListApi(countryId) async {
    try {
      final statePayload = {"CountryId": countryId ?? ""};
      Response stateResponse = await Dio().post(
          "http://raviestaps-002-site18.gtempurl.com/app/getstate",
          data: statePayload);

      // print(stateResponse);
      // print(statePayload);
      final stateResult = GetStateRes.fromJson(stateResponse.data);
      setState(() {
        _getStateRes = stateResult;
      });
    } catch (e) {
      showErrorMessage(context, "Error occured!!!");
    }
  }

  final ValueNotifier<stateListData?> _selectState = ValueNotifier(null);

  Widget _selectStateWidget() {
    return ValueListenableBuilder(
        valueListenable: _selectState,
        builder: (context, value, child) {
          return SizedBox(
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(8),
              value: _selectState.value?.state ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final cityValue = _getStateRes?.data!
                    .where((element) => element.state == v)
                    .toList();
                _selectState.value = cityValue!.first;
                await getCityListApi(_selectState.value?.stateId ?? '');
              },
              items: _getStateRes?.data!
                  .map((e) => DropdownMenuItem(
                        value: e.state ?? "",
                        child: Text(
                          e.state ?? "",
                          style:
                              TextStyles.getSubTita12(textColor: cBlackColor),
                        ),
                      ))
                  .toList(),
              hintText: Text(
                'Select State',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }

  final ValueNotifier<cityListData?> _selectCity = ValueNotifier(null);

  Widget _selectCityWidget() {
    return ValueListenableBuilder(
        valueListenable: _selectCity,
        builder: (context, value, child) {
          return SizedBox(
            child: CDropdownButton(
              borderRadius: BorderRadius.circular(8),
              value: _selectCity.value?.city ?? "",
              boaderColor: cTextfeildBdrColor,
              onChanged: (v) async {
                final cityValue = _getCityRes?.data!
                    .where((element) => element.city == v)
                    .toList();
                _selectCity.value = cityValue!.first;
              },
              items: _getCityRes?.data!
                  .map((e) => DropdownMenuItem(
                        value: e.city ?? "",
                        child: Text(
                          e.city ?? "",
                          style:
                              TextStyles.getSubTita12(textColor: cBlackColor),
                        ),
                      ))
                  .toList(),
              hintText: Text(
                'Select City',
                style: TextStyles.getSubTita12(textColor: cBlackColor),
              ), hint: Text(''),
            ),
          );
        });
  }

  addClientApi() async {
    _isLoading.value == true;
    final RId = Preferences.getRId();
    try {
      final addClientPayload = {
        "Rid": RId ?? '',
        "status": "1",
        "Type": _selectOrg.value?.type ?? "",
        "clientname": _docnameController.text,
        "Organization": _organizationController.text,
        "MobileNo": _mobileController.text,
        "Address": _addressController.text,
        "EmailId": _emailController.text,
        "City": _selectCity.value?.cityId ?? "",
        "State": _selectState.value?.stateId ?? "",
        "Area": _selectArea.value?.areaId ?? "",
        "Country": _selectCountry.value?.countryId ?? "",
        "companyId": companyID ?? "",
        "latitude":_latitudeController.text,
        "longitude":_longitudeController.text
      };
      final addClientResponse =
          await Dio().post(Endpoints.ADD_CLIENT, data: addClientPayload);
      final addClientResult = AddDoctorRes.fromJson(addClientResponse.data);
      _isLoading.value == false;
      print(addClientResponse);
      print(addClientResult);
      if (addClientResult.message == "success" &&
          (addClientResponse.statusCode == 200 ||
              addClientResponse.statusCode == 201)) {
        showSuccessMessage(context, "Client successfully Added !!");
        Get.toNamed(AppRoutes.myClientsScreen);
      } else {
        showErrorMessage(context, addClientResult.message ?? "");
      }
      _isLoading.value == false;
    } catch (e) {
      showErrorMessage(context, " {$e}");
    }
    _isLoading.value == false;
  }


  @override
  void initState() {
    getAreaListApi();
    getTypeListApi();
    getCountryListApi();
    _getCurrentLocation();
    super.initState();
  }
}

class DoctorMapScreen extends StatefulWidget {
  final LatLng initialLocation;

  const DoctorMapScreen({super.key, required this.initialLocation});

  @override
  _DoctorMapScreenState createState() => _DoctorMapScreenState();
}

class _DoctorMapScreenState extends State<DoctorMapScreen> {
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
    _getAddressFromLatLng(position);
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
