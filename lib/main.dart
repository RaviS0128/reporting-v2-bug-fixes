import 'dart:async';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' as gett;
import 'package:google_fonts/google_fonts.dart';
import 'package:reportingplush/utils/commanloader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import '../../../utils/local_storage_dart';
import 'constants/cColors.dart';
import 'constants/image_constants.dart';
import 'firebase_options.dart';
import 'modals/services/reportin_endpoints.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  )
      .then(
        (value) {
      print("FIREBASE APP $value");

    },
  );
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  await initializeService();
  await Preferences.initSharedPreference();
  CommanLoader().configEasyLoading();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((_) {

    runApp(EntroLabApp());
  });
}



class EntroLabApp extends StatelessWidget {
  const EntroLabApp({super.key});

  @override
  Widget build(BuildContext context) {

    return Sizer(builder: (context, orientation, screenType) {
      return gett.GetMaterialApp(
        navigatorKey: navigatorKey,
        color: cPrimeryColor2,
        builder: EasyLoading.init(),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          applyElevationOverlayColor: true,
          textTheme: GoogleFonts.dmSansTextTheme(Theme.of(context).textTheme),
          fontFamily: "DmSans",
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: AppRoutes.initial,
        getPages: AppPages.routes,
        home: Container(
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(ImageConstants.bgImagePng),
                  fit: BoxFit.cover)),
        ),
      );
    });
  }
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      autoStart: false,
      foregroundServiceTypes: [AndroidForegroundType.location, AndroidForegroundType.dataSync],
    ),
    iosConfiguration: IosConfiguration(
      onForeground: onStart,
      onBackground: (service) => false,
    ),
  );
}

Timer? _bgTimer; // to cancel later

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();

  }

  _bgTimer = Timer.periodic(Duration(seconds: 300), (timer) {
    print("Background function called at: ${DateTime.now()}");
    checkGeofence();
    // Your code here
  });

  // Stop service
  service.on('stopService').listen((event) {
    _bgTimer?.cancel();
    service.stopSelf();
  });
}



Future<void> checkGeofence() async {

  // Get current location
  Position position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  var address = await getAddress(position.latitude, position.longitude);

  print( "New address >>>>>>>>>>>>>>>> $address  ");

  addAdress(position.latitude,position.longitude,address);
}


addAdress(var lat , var long, var address) async {
 try {
  SharedPreferences pref = await SharedPreferences.getInstance();

  String rid = pref.getString("RId")??"";
  String companyID = pref.getString("companyID")??"";



  // var address = await getAddress(lat, long);

  // print( "New address >>>>>>>>>>>>>>>> ${address}  ");


    final payload = {
      'RId':rid,
      'latitude': '$lat',
      'longitude': '$long',
      'Address': '$address',
      'locdate': (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
      'companyId': companyID
    };


    print( "New payload >>>>>>>>>>>>>>>> $payload  ");
    Response checkInResponse = await Dio().post(
      Endpoints.Add_Location,
      data: payload,
    );
    print(" getClockOut:${checkInResponse.statusCode} ");
    print(" getClockOut:${checkInResponse.data} ");
  // WidgetsBinding.instance.addPostFrameCallback((_) {
  //   if (navigatorKey.currentContext != null) {
  //     showErrorMessage(navigatorKey.currentContext!, "Your message here");
  //   }
  // });

  } catch (e) {
    print("Error fetching check-in data: $e");
    // if(navigatorKey.currentContext!=null)
    //   {
    //     showErrorMessage(navigatorKey!.currentContext!, "$e");
    //   }

  }
}



getAddress (var lat,var long) async {
  List<Placemark> placemarks = await placemarkFromCoordinates(
    lat,
    long,
  );

  if (placemarks.isNotEmpty) {
    Placemark placemark = placemarks[0];
    String fullAddress =
        " ${placemark.name}  ${placemark.thoroughfare} ${placemark.subLocality} ${placemark.locality} ${placemark.administrativeArea} ${placemark.postalCode}, ${placemark.country}";

    return fullAddress;
  } else {
    return "";
  }
}
