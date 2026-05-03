import 'package:shared_preferences/shared_preferences.dart';

class PrefUtil {
  PrefUtil._();

  static late SharedPreferences prefs;

  static Future<void> initPrefs() async {
    prefs = await SharedPreferences.getInstance();
  }

  static Future<void> clearAllPrefs() async {
    await prefs.clear();
  }
}
