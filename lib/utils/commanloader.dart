import 'package:flutter_easyloading/flutter_easyloading.dart';

class CommanLoader {
  configEasyLoading() {
    EasyLoading.instance
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.light
      ..indicatorSize = 50.0
      ..radius = 10.0

      ..dismissOnTap = false;
  }

  dismissEasyLoader() {
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
  }
}
