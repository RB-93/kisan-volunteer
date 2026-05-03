import 'package:flutter/material.dart';

import 'pref_util.dart';

Future<dynamic> push(BuildContext context, Widget screen) async {
  return await Navigator.push(
      context, MaterialPageRoute(builder: ((context) => screen)));
}

void pop(BuildContext context) {
  return Navigator.pop(context);
}

void popAll(BuildContext context) {
  return Navigator.popUntil(
    context,
    (route) => route.isFirst,
  );
}

Future<dynamic> replace(BuildContext context, Widget screen, {String? name}) {
  return Navigator.pushReplacement(
    context,
    MaterialPageRoute(
        builder: ((context) => screen), settings: RouteSettings(name: name)),
  );
}

Future<dynamic> replaceUntil(BuildContext context, Widget screen,
    {String? name}) {
  return Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: ((context) => screen)),
    (route) => false,
  );
}
