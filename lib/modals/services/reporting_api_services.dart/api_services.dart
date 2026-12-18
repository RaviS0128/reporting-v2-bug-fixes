// import 'package:dio/dio.dart';

// import '../reportin_endpoints.dart';

// class ApiService {
//   final Dio _dio = Dio();

//   Future<Response> login(String username, String password) async {
//     try {
//       final response = await _dio.post(
//         Endpoints.LOGIN,
//         data: {
//           'username': username,
//           'password': password,
//         },
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<Response> fetchAreaList(String rid) async {
//     try {
//       final response = await _dio.post(
//         Endpoints.AREA_LIST,
//         data: {'Rid': rid},
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<Response> fetchDoctorList(
//       String city, String rid, String deptId) async {
//     try {
//       final response = await _dio.post(
//         Endpoints.DOCTOR_LIST,
//         data: {'city': city, 'Rid': rid, 'Deptid': deptId},
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<Response> getCheckin(String rid) async {
//     try {
//       final response = await _dio.post(
//         Endpoints.GET_CHECKIN,
//         data: {'RId': rid},
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<Response> sendCheckinOrCheckout(
//       {required String type,
//       required String latitude,
//       required String longitude,
//       required String rid,
//       required String areaId,
//       required String doctorId,
//       required String deptId,
//       required String image}) async {
//     final url = type == "1" ? Endpoints.SEND_CHECKIN : Endpoints.SEND_CHECKOUT;
//     final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
//     try {
//       final response = await _dio.post(
//         url,
//         data: {
//           'latitude': latitude,
//           'longitude': longitude,
//           'locdate': timestamp.toString(),
//           'RId': rid,
//           'areaid': areaId,
//           'doctorid': doctorId,
//           'type': deptId,
//           type == "1" ? 'checkin_image' : 'checkout_image': image,
//           'Address': "Sample Address", // Replace with your address fetch logic
//         },
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }
// }
