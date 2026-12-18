// ignore_for_file: unused_field
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' as gett;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reportingplush/Gdialog/WithWhomDialog.dart';
import 'package:reportingplush/constants/image_constants.dart';
import 'package:reportingplush/modals/AddProductModel/AllGiftValues.dart';
import 'package:reportingplush/view/AddProductScreen/AddProductScreen.dart';

import '../../components/cButton.dart';
import '../../components/cTextFormFeild.dart';
import '../../constants/cColors.dart';
import '../../modals/AddProductModel/AllSampleValues.dart';
import '../../modals/AddProductModel/ProductModel.dart';
import '../../modals/reporting_res/get_check_in_data_res.dart';
import '../../modals/reporting_res/get_to_whome_res.dart';
import '../../modals/reporting_res/submit_check_in_data_res.dart';
import '../../modals/services/reportin_endpoints.dart';
import '../../resourses/text_styles.dart';
import '../../routes/app_routes.dart';
import '../../utils/display_utils.dart';
import '../../utils/local_storage_dart';
import '../NewOrderProducts/productTable.dart';

class TackOrderScreen extends StatefulWidget {
  final areaId;
  final docId;
  final latitude;
  final longitude;
  final type;
  GetCheckInDataRes? getCheckInDataResnew;
  String? areaName;
  String? clientName;
  TackOrderScreen(
      {super.key, this.areaId, this.docId, this.latitude, this.longitude, this.type, this.getCheckInDataResnew, this.areaName, this.clientName});

  @override
  _TackOrderScreenState createState() => _TackOrderScreenState();
}

class _TackOrderScreenState extends State<TackOrderScreen> {
  String selectedPerson = 'Alone';
  final _remarkController = TextEditingController();
  XFile? _capturedImage;
  final ValueNotifier<bool> _isLoading2 = ValueNotifier(false);
  bool isLoading = false;
  List<GetWhomeData> options = [];
  String? _address;
  Position? position;
  Position? _currentPosition;
  final companyId = Preferences.getCompanyID();
  final loginid = Preferences.getUserName();
  final address = Preferences.getAddress();
  final RId = Preferences.getRId();
  final loginId = Preferences.getloginID();
  final companyLevel = Preferences.getCompanyLevel();
  final companyID = Preferences.getCompanyID();
  // final type = Preferences.getType();
  final doctorId = Preferences.getDoctorId();
  final areaId = Preferences.getAreaId();
  var isSelfiee = Preferences.getSelfee();

  bool isProductAdded = false;
  bool isGiftAdded = false;
  bool isSampleAdded = false;

  bool isAllProduct =true;

  String productValues = "";
  String sample_Items = "";
  String gift_Items = "";
  GetProductResponse? pharmaproduct;
  AllHardware? allHardware;
  AllGiftValues? giftValues;
  Allsamplevalues? sampleValues;



  fetchData() async {
    setState(() {
      isLoading = true;
    });

    final dio = Dio();
    const String url = Endpoints.GET_WHOM;

    try {
      final response = await dio.post(
        url,
        data: {
          "companyId": companyId ?? "",
        },
      );

      if (response.statusCode == 200) {
        final GetToWhomeRes result = GetToWhomeRes.fromJson(response.data);
        if (result.data != null) {
          setState(() {
            options = result.data!;
            WithWhomDialog.options=result.data!;
          });
        }
      } else {
        print("Error: ${response.statusMessage}");
      }
    } catch (e) {
      print("Exception: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showEditDialog(BuildContext context) {
    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data available. Please try again.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Person'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: options.map((GetWhomeData option) {
                return ListTile(
                  title: Text(option.withwhom ?? ""),
                  onTap: () {
                    setState(() {
                      selectedPerson = option.withwhom ?? "Unknown";
                    });
                    Navigator.of(context).pop();
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    log(">>>>>>${widget.areaId},${widget.type},${widget.docId}");
    checkPermissions();
    super.initState();
    fetchData();
  }

  _openCameraAndCheckin() async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        setState(() {
          _capturedImage = image;
        });
      }
    } catch (e) {
      print("Error while capturing image: $e");
      showErrorMessage(context, "Failed to capture image.");
    }
  }

  DateTime? fixedDate;
  String getCorrectDate() {
    fixedDate = DateTime.now(); // 05/11/2024
    return DateFormat('dd/MM/yyyy').format(fixedDate!);
  }

  @override
  Widget build(BuildContext context) {
    print("print......:>$areaId+$doctorId+${widget.type}");
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: cblueColor,
        title: Text(
          'Order',
          style: TextStyles.getSubTital20(textColor: cWhiteColor),
        ),
        centerTitle: true,
        leading: InkWell(
          onTap: (){
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back,
            color: cWhiteColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Visibility(
                visible: isSelfiee == "1",
                child: Container(
                child:  _capturedImage==null? SizedBox(
                    height: 45,
                    width: getWidth(context),
                    child: CButton(
                      borderRadius: 10.0,
                      color: cblueColor,
                      onPressed: () {
                        _openCameraAndCheckin();
                      },
                      text: Text(
                        'Take Selfie',
                        style: TextStyles.getSubTita16(textColor: cWhiteColor),
                      ),
                    ),
                  ):
                  Stack(
                    children: [

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10), // Adjust the radius as needed
                        child: Image.file(
                          File(_capturedImage!.path),
                          height: 100,
                          width: 100,
                          fit: BoxFit.fill,
                        ),
                      ),

                      Positioned(
                          right: 0,
                          child: InkWell(
                              onTap: (){
                                setState(() {
                                  _capturedImage=null;
                                });
                              },
                              child: Icon(Icons.cancel,color: Colors.white,)))
                    ],
                  ),
                ),
              ),

              vGap(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(getCorrectDate()),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(widget.areaName!),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.person, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(widget.clientName!),
                    ],
                  ),
                ],
              ),
              vGap(20),
              SizedBox(height: 16),


              Card(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0,vertical: 15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [

                           Image.asset(ImageConstants.ic_product,height: 20,width: 20,),
                            hGap(10),
                            Text("Product",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            isProductAdded?
                            Image.asset(ImageConstants.ic_check,height: 20,width: 20,):
                            Image.asset(ImageConstants.ic_cancel,height: 15,width: 15,),
                            hGap(10),
                            Text( isProductAdded?"Added":"No  Added",style: TextStyle(color:  isProductAdded?Colors.green:Colors.grey),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: (){

                              if(companyLevel=="Hardware")
                              {
                                  Navigator.push(context, MaterialPageRoute(builder: (context)=>ProductOrderScreen(allHardware: allHardware,))).then((value){

                                    log("ADD Values >>> $value");
                                    if(value!=null)
                                    {
                                      setState(() {
                                        allHardware=value;
                                        productValues=allHardware!.sendValues;
                                        isProductAdded=true;
                                      });
                                    }
                                  });
                                }
                              else
                                {


                                  Navigator.push(context, MaterialPageRoute(builder: (context)=>Addproductscreen(title: "Product",pharmaProduct: pharmaproduct,))).then((value){

                                    log("ADD Values >>> $value");
                                    if(value!=null)
                                      {


                                        setState(() {
                                          pharmaproduct = value;
                                          productValues=pharmaproduct!.savedate!;
                                          isProductAdded=true;
                                        });
                                      }
                                  });
                                }

                            //


                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                 borderRadius: BorderRadius.circular(10.0)
                              ),
                              child:
                              Text(isProductAdded?"Edit":"Add",style: TextStyle(color: Colors.white),)
                            ),
                          ),
                        ),
                      )

                    ],

                  ),
                ),
              ),
              vGap(10),
              Card(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0,vertical: 15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            Image.asset(ImageConstants.ic_giftbox,height: 20,width: 20,),
                            hGap(10),
                            Text("Gift",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            isGiftAdded?
                            Image.asset(ImageConstants.ic_check,height: 20,width: 20,):
                            Image.asset(ImageConstants.ic_cancel,height: 15,width: 15,),                          hGap(10),
                            Text( isGiftAdded?"Added":"No  Added",style: TextStyle(color:  isProductAdded?Colors.green:Colors.grey),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: (){
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>Addproductscreen(title: "Gift",allGiftValues: giftValues,))).then((value){

                                log("ADD Values >>> $value");
                                if(value!=null)
                                {
                                  setState(() {
                                    giftValues=value;
                                    gift_Items=giftValues!.values!;
                                    isGiftAdded=true;
                                  });
                                }
                              });




                            },
                            child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(10.0)
                                ),
                                child:
                                Text(isGiftAdded?"Edit":"Add",style: TextStyle(color: Colors.white),)                          ),
                          ),
                        ),
                      )

                    ],

                  ),
                ),
              ),
              vGap(10),
              Visibility(
                visible: companyLevel!="Hardware",

                child: Card(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.0,vertical: 15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Row(
                            children: [
                              Image.asset(ImageConstants.ic_sample,height: 20,width: 20,),
                              hGap(10),
                              Text("Sample",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                            ],
                          ),
                        ),

                        Expanded(
                          flex: 1,
                          child: Row(
                            children: [
                              isSampleAdded?
                              Image.asset(ImageConstants.ic_check,height: 20,width: 20,):
                              Image.asset(ImageConstants.ic_cancel,height: 15,width: 15,),                          hGap(10),
                              Text( isSampleAdded?"Added":"No  Added",style: TextStyle(color:  isProductAdded?Colors.green:Colors.grey),),
                            ],
                          ),
                        ),

                        Expanded(
                          flex: 1,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: (){
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>Addproductscreen(title: "Sample",allsamplevalues: sampleValues,))).then((value){

                                  log("ADD Values >>> $value");
                                  if(value!=null)
                                  {
                                    setState(() {

                                      sampleValues = value;
                                      sample_Items=sampleValues!.values!;
                                      isSampleAdded=true;
                                    });
                                  }
                                });

                              },
                              child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
                                  decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(10.0)
                                  ),
                                  child:
                                  Text(isSampleAdded?"Edit":"Add",style: TextStyle(color: Colors.white),)                          ),
                            ),
                          ),
                        )

                      ],

                    ),
                  ),
                ),
              ),
             /* vGap(10),
              Card(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.0,vertical: 15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            Image.asset(ImageConstants.ic_sample,height: 20,width: 20,),
                            hGap(10),
                            Text("Order",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            isSampleAdded?
                            Image.asset(ImageConstants.ic_check,height: 20,width: 20,):
                            Image.asset(ImageConstants.ic_cancel,height: 15,width: 15,),                          hGap(10),
                            Text( isSampleAdded?"Added":"No  Added",style: TextStyle(color:  isProductAdded?Colors.green:Colors.grey),),
                          ],
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: (){
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>ProductOrderScreen()));
                              setState(() {


                                isSampleAdded=true;
                              });
                            },
                            child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(10.0)
                                ),
                                child:
                                Text(isSampleAdded?"Edit":"Add",style: TextStyle(color: Colors.white),)                          ),
                          ),
                        ),
                      )

                    ],

                  ),
                ),
              ),*/

              Row(
                children: [
                  Icon(Icons.person, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('with:'),
                  SizedBox(width: 8),
                  Icon(Icons.check, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    selectedPerson, // Display the selected value
                    style: TextStyle(color: Colors.green),
                  ),
                  Spacer(),
                  InkWell(
                    onTap: () async {
                      // _showEditDialog(context);

                      String result  = await WithWhomDialog.show(context);
                      setState(() {
                        print("Result $result");

                        selectedPerson = result ?? "Unknown";
                      });

                    },

                    child: Row(
                      children: [
                        Text('Edit', style: TextStyle(color: Colors.blue)),
                        SizedBox(width: 4),
                        Icon(Icons.edit, color: Colors.blue),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              CTextFormField(
                keyboardType: TextInputType.text,
                controller: _remarkController,
                hintText: 'Remark',
                borderRadius: 8.0,
                borderSide: BorderSide(color: cblueColor),
                maxLines: 5,
              ),
              SizedBox(height: 16),
              SizedBox(
                height: 45,
                width: getWidth(context),
                child: CButton(
                  borderRadius: 10.0,
                  color: cblueColor,
                  onPressed: () async {
                    log(">>>>>>>>>>>>>>>>>>${widget.getCheckInDataResnew!.data![0].areaId!}");
                    log(">>>>>>>>>>>>>>>>>>${widget.getCheckInDataResnew!.data![0].type!}");
                    log(">>>>>>>>>>>>>>>>>>${widget.getCheckInDataResnew!.data![0].ClientId!}");


                   // await checkOutUserApi();
                   //
                    if(isSelfiee == "1"&&_capturedImage==null)
                      {
                        showErrorMessage(context, "Selfiee is required");
                        return;
                      }


                    if(companyLevel=="Hardware")
                      {
                        await addOtherReport();
                      }
                    else
                      {
                        await addReportUserApi();
                      }

                  },
                  text: Text(
                    'Submit',
                    style: TextStyles.getSubTita16(textColor: cWhiteColor),
                  ),
                ),
              ),
              
            ],
          ),
        ),
      ),
    );
  }

  checkOutUserApi() async {
    _isLoading2.value = true;

    try {
      /* final checkOutPayload =
          // {
          //   "latitude": "17.8292928",
          //   "longitude": "72.273738",
          //   "Address": "PUNE",
          //   "RId": "1013",
          //   "doctorid": "772",
          //   "areaid": "2248",
          //   "reportdate": "01/11/2024",
          //   "Type": "1",
          //   "remark": "Test",
          //   "loginid": "USER",
          //   "withwhom": "RSM",
          //   "checkout_image": "test.jpg",
          //   "companyId": "2"
          // };
      {
        "latitude": widget.latitude,
        "longitude": widget.longitude,
        "Address": _address ?? '',
        "RId": RId ?? "",
        "doctorid": doctorId,
        "reportdate": DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        "areaid": "2248", //areaId??"",
        "loginid": loginid ?? "",
        "Type": widget.type == 'DOCTOR' ? 1 : 2,
        "withwhom": selectedPerson,
        "remark": _remarkController.text,
        "checkout_image": _capturedImage?.name ?? "",
        "companyId": companyId ?? ""
        // "check_out": 1,
        // "Cid":1,
      };*/

      final checkOutPayload  = {
        'RId':RId ?? "",
        'latitude':  widget.latitude,
        'longitude':  widget.longitude,
        'Address':  _address ?? '',
        'clientid':widget.getCheckInDataResnew!.data![0].ClientId!.toString(),
        'areaid':widget.getCheckInDataResnew!.data![0].areaId!.toString(),
        'remark':  _remarkController.text,
        'withwhom': 'alone',
        'reportdate': DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        'Type': widget.getCheckInDataResnew!.data![0].type!.toString(),
        'companyId': companyId ?? ""
      };

      log("checkOutPayload>>>>>>>>>>$checkOutPayload");
      final checkOutResponse =
      await Dio().post(Endpoints.ADD_NOTE, data: checkOutPayload);
      print(checkOutResponse);
      final checkOutResult =
      SubmitCheckInDataRes.fromJson(checkOutResponse.data);
      _isLoading2.value = false;
      print(checkOutResponse);
      print(checkOutResult);
      print("checkOutResponse------->$checkOutResponse");
      if (checkOutResult.message == "success" &&
          (checkOutResponse.statusCode == 200 ||
              checkOutResponse.statusCode == 201)) {
        showSuccessMessage(context, "Check-out successful!");
        gett.Get.toNamed(AppRoutes.btmNavigationScreen);
      }
    } catch (e) {
      print(e);
      showErrorMessage(context, "Error occured while checking out.");
    }
  }
  addReportUserApi() async {
    _isLoading2.value = true;

    try {
      var isSelfiee = Preferences.getSelfee();

      /* final checkOutPayload =
          // {
          //   "latitude": "17.8292928",
          //   "longitude": "72.273738",
          //   "Address": "PUNE",
          //   "RId": "1013",
          //   "doctorid": "772",
          //   "areaid": "2248",
          //   "reportdate": "01/11/2024",
          //   "Type": "1",
          //   "remark": "Test",
          //   "loginid": "USER",
          //   "withwhom": "RSM",
          //   "checkout_image": "test.jpg",
          //   "companyId": "2"
          // };
      {
        "latitude": widget.latitude,
        "longitude": widget.longitude,
        "Address": _address ?? '',
        "RId": RId ?? "",
        "doctorid": doctorId,
        "reportdate": DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        "areaid": "2248", //areaId??"",
        "loginid": loginid ?? "",
        "Type": widget.type == 'DOCTOR' ? 1 : 2,
        "withwhom": selectedPerson,
        "remark": _remarkController.text,
        "checkout_image": _capturedImage?.name ?? "",
        "companyId": companyId ?? ""
        // "check_out": 1,
        // "Cid":1,
      };*/

      final checkOutPayload  = {
        'RId':RId ?? "",
        'latitude':  widget.latitude,
        'longitude':  widget.longitude,
        'Address':  _address ?? '',
        'clientid':widget.getCheckInDataResnew!.data![0].ClientId!.toString(),
        'areaid':widget.getCheckInDataResnew!.data![0].areaId!.toString(),
        'remark':  _remarkController.text,
        'withwhom': selectedPerson,
        'reportdate': DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        'Type': widget.getCheckInDataResnew!.data![0].type!.toString(),
        'companyId': companyId ?? "",
        'product_Items': productValues ?? "",
        'sample_Items': sample_Items ?? "",
        'gift_Items': gift_Items ?? "",
        'loginid':loginId,
         'checkout_image':""
      };

      MultipartFile? file;
      if(isSelfiee == "1")
      {
        if (_capturedImage != null){
          File image= File(_capturedImage!.path);
          file =await MultipartFile.fromFile(image.path, filename: image.uri.pathSegments.last);
        }
      }

      FormData  formData = FormData.fromMap({
        'RId':RId ?? "",
        'latitude':  widget.latitude,
        'longitude':  widget.longitude,
        'Address':  _address ?? '',
        'clientid':widget.getCheckInDataResnew!.data![0].ClientId!.toString(),
        'areaid':widget.getCheckInDataResnew!.data![0].areaId!.toString(),
        'remark':  _remarkController.text,
        'withwhom': selectedPerson,
        'reportdate': DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        'Type': widget.getCheckInDataResnew!.data![0].type!.toString(),
        'companyId': companyId ?? "",
        'product_Items': productValues ?? "",
        'sample_Items': sample_Items ?? "",
        'gift_Items': gift_Items ?? "",
        'loginid':loginId,
        'checkout_image':file
      });


      log("checkOutPayload>>>>>>>>>>$checkOutPayload");
      final checkOutResponse =
      await Dio().post(Endpoints.ADD_REPORT, data: formData);
      print(checkOutResponse);
      final checkOutResult =
      SubmitCheckInDataRes.fromJson(checkOutResponse.data);
      _isLoading2.value = false;
      print(checkOutResponse);
      print(checkOutResult);
      print("checkOutResponse------->$checkOutResponse");
      if (checkOutResult.message == "success" &&
          (checkOutResponse.statusCode == 200 ||
              checkOutResponse.statusCode == 201)) {
        showSuccessMessage(context, "Check-out successful!");
        gett.Get.toNamed(AppRoutes.btmNavigationScreen);
      }
    } catch (e) {
      print(e);
      showErrorMessage(context, "Error occured while checking out.");
    }
  }
  addOtherReport() async {
    _isLoading2.value = true;

    try {
      /* final checkOutPayload =
          // {
          //   "latitude": "17.8292928",
          //   "longitude": "72.273738",
          //   "Address": "PUNE",
          //   "RId": "1013",
          //   "doctorid": "772",
          //   "areaid": "2248",
          //   "reportdate": "01/11/2024",
          //   "Type": "1",
          //   "remark": "Test",
          //   "loginid": "USER",
          //   "withwhom": "RSM",
          //   "checkout_image": "test.jpg",
          //   "companyId": "2"
          // };
      {
        "latitude": widget.latitude,
        "longitude": widget.longitude,
        "Address": _address ?? '',
        "RId": RId ?? "",
        "doctorid": doctorId,
        "reportdate": DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        "areaid": "2248", //areaId??"",
        "loginid": loginid ?? "",
        "Type": widget.type == 'DOCTOR' ? 1 : 2,
        "withwhom": selectedPerson,
        "remark": _remarkController.text,
        "checkout_image": _capturedImage?.name ?? "",
        "companyId": companyId ?? ""
        // "check_out": 1,
        // "Cid":1,
      };*/
      var isSelfiee = Preferences.getSelfee();

      final checkOutPayload  = {
        'RId':RId ?? "",
        'latitude':  widget.latitude,
        'longitude':  widget.longitude,
        'Address':  _address ?? '',
        'clientid':widget.getCheckInDataResnew!.data![0].ClientId!.toString(),
        'areaid':widget.getCheckInDataResnew!.data![0].areaId!.toString(),
        'remark':  _remarkController.text,
        'withwhom': selectedPerson,
        'reportdate': DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        'Type': widget.getCheckInDataResnew!.data![0].type!.toString(),
        'companyId': companyId ?? "",
        'product_Items': productValues ?? "",
        'sample_Items': sample_Items ?? "",
        'gift_Items': gift_Items ?? "",
        'loginid':loginId,
        'checkout_image':""

      };


      MultipartFile? file;
      if(isSelfiee == "1")
      {
        if (_capturedImage != null){
          File image= File(_capturedImage!.path);
          file =await MultipartFile.fromFile(image.path, filename: image.uri.pathSegments.last);
        }
      }

      FormData  formData = FormData.fromMap({
        'RId':RId ?? "",
        'latitude':  widget.latitude,
        'longitude':  widget.longitude,
        'Address':  _address ?? '',
        'clientid':widget.getCheckInDataResnew!.data![0].ClientId!.toString(),
        'areaid':widget.getCheckInDataResnew!.data![0].areaId!.toString(),
        'remark':  _remarkController.text,
        'withwhom': selectedPerson,
        'reportdate': DateFormat('dd/MM/yyyy').format(fixedDate!).trim(),
        'Type': widget.getCheckInDataResnew!.data![0].type!.toString(),
        'companyId': companyId ?? "",
        'product_Items': productValues ?? "",
        'sample_Items': sample_Items ?? "",
        'gift_Items': gift_Items ?? "",
        'loginid':loginId,
        'checkout_image':file
      });

      log("checkOutPayload>>>>>>>>>>$checkOutPayload");
      final checkOutResponse =
      await Dio().post(Endpoints.ADD_OTHER_REPORT, data: formData);
      print(checkOutResponse);
      final checkOutResult =
      SubmitCheckInDataRes.fromJson(checkOutResponse.data);
      _isLoading2.value = false;
      print(checkOutResponse);
      print(checkOutResult);
      print("checkOutResponse------->$checkOutResponse");
      if (checkOutResult.message == "success" &&
          (checkOutResponse.statusCode == 200 ||
              checkOutResponse.statusCode == 201)) {
        showSuccessMessage(context, "Check-out successful!");
        gett.Get.toNamed(AppRoutes.btmNavigationScreen);
      }
    } catch (e) {
      print(e);
      showErrorMessage(context, "Error occured while checking out.");
    }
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
    Map<Permission, PermissionStatus> permissionStatus = await [
      Permission.location,
      Permission.camera,
    ].request();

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
    final permissionStatus = await [
      Permission.location,
      Permission.camera,
    ].request();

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
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );
      setState(() {
        _currentPosition = position;
      });
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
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
}
