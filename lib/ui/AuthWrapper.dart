import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../bloc/login/login_bloc.dart';
import '../constant/constant.dart';
import '../main.dart';
import 'homescreen.dart';
import 'login_screen.dart';
import 'widget/app_colors.dart';
import 'widget/constro_curves.dart';
import 'widget/measurements.dart';

class AuthWrapper extends StatefulWidget {
  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    getUserAgentString();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  getUserAgentString() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    if (kIsWeb) {
      //  userAgent = '${packageInfo.appName}/${packageInfo.version}';
      userAgent =
          '${packageInfo.appName}/${packageInfo.version} (${Platform.operatingSystem} ${Platform.operatingSystemVersion})';
      print("app is $userAgent");
      print("web is $userAgent");
    } else {
      userAgent =
          '${packageInfo.appName}/${packageInfo.version} (${Platform.operatingSystem} ${Platform.operatingSystemVersion})';
      print("app is $userAgent");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) => current != previous,
      bloc: LoginBloc(apiService: getIt())..add(AppStarted()),
      builder: (context, state) {
        if (state.status == Status.success) {
          return HomeScreen();
        } else if (state.status == Status.unauthenticated) {
          return LoginScreen();
        } else {
          return SafeArea(
            top: false,
            child: Scaffold(
              body: Column(
                children: [
                  const KisanCurves(),
                  const Spacer(),
                  const Text(
                    'Powered by',
                    style: TextStyle(color: darkGreen),
                  ),
                  const Gap(defaultPadding / 2),
                  Image.asset(
                    'assets/images/greenpass_logo.png',
                    height: 50,
                  ),
                  const Spacer(),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}
