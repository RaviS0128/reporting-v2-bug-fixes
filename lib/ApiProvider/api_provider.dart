

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../modals/services/reportin_endpoints.dart';
import '../utils/display_utils.dart';
import '../utils/local_storage_dart';

class ApiProvider{


 Future<Response?> getAllEomplyee(BuildContext context) async {
    try {
      final RId = Preferences.getRId();
      final companyID = Preferences.getCompanyID();

      Response response = await Dio().post(
        Endpoints.GET_ALL_EMPLOYEE,
        data:  {
      'Rid': RId,
      'Post': 'RSM',
      'companyId': companyID,
      },
      );


      return response;
      // print(cityResponse);
      // print(cityPayload);

    } catch (e) {
      showErrorMessage(context, "Error occured!!! $e");
      return null;

    }
  }






}
