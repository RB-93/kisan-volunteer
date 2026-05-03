import 'dart:io';

class Environment {
  static String? eventCode;

  /// TEST ENV
  // static const apiHost = "https://id.kisan.co.in";
  // static const clientId = 'a8da921b-2a66-4beb-993c-da3dc22971e0';
  //static const clientSecret = '3178c964-9121-4077-819b-2eef75fadc82';
//  static const appVersion = '1.0.5';

  /// PROD ENV
  static const apiHost = 'https://id.kisan.in';
  static const clientId = '9218b62a-4d1a-42e4-b1d1-86232eca9ec0';
// static const clientSecret = 'a5d43fd9-9e06-43d5-a51f-fc3293be25a3';
  static const appVersion = '1.0.5';
}
