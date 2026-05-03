import 'package:flutter/foundation.dart';

String userAgent = "";
String eventCode = 'KISAN25';
String selectedTypeCode = "";
const defaultRadialVal = 20.0;
int permissionCount = 0;
String token = "";

String get source {
  if (kIsWeb) {
    return 'web';
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'android';
  }

  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return 'iOS';
  }

  throw 'undefined';
}
