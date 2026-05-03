import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welcome_flutter/constant/Environment.dart';
import 'package:welcome_flutter/ui/onsite_form_screen.dart';

import '../bloc/login/login_bloc.dart';
import '../constant/constant.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import 'enter_mobile_screen.dart';
import 'login_screen.dart';
import 'onsite_enter_mobile_screen.dart';
import 'ready_to_scan_screen.dart';
import 'scan_screen.dart';
import 'team_badge_enter_mobile_screen.dart';
import 'volunteer_list_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SharedPreferences prefs;

  String? role;

  @override
  void initState() {
    super.initState();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    setState(() {
      //  String? responseToken = prefs.getString('token');
      role = prefs?.getString('role') ?? "";
      token = prefs?.getString('token') ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: white,
          centerTitle: true,
          title: Container(
              margin: const EdgeInsets.only(top: 8),
              height: 100,
              child: SizedBox(
                height: 130,
                width: 130,
                child: SvgPicture.asset("assets/images/logo_green.svg"),
              )),
          actions: [
            role == 'volunteer_admin'
                ? ElevatedButton(
                    style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.all(Color(0xff005728))),
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: ((context) => VolunteerListScreen())));
                    },
                    child: const Text(
                      'Manage',
                      style: TextStyle(color: white, fontWeight: FontWeight.bold),
                    ),
                  )
                : SizedBox(),
            PopupMenuButton(
                icon: const Icon(
                  Icons.more_vert,
                  color: black,
                ),
                itemBuilder: ((context) {
                  return [
                    PopupMenuItem(
                      enabled: false,
                      child: Text(
                        prefs.getString('name') ?? '',
                        style: const TextStyle(
                          color: darkGreen,
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      child: const Text(
                        'Logout',
                        style: TextStyle(color: red, fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        context.read<LoginBloc>().add(LogoutEvent());
                        await replaceUntil(context, LoginScreen());
                      },
                    ),
                   
                    PopupMenuItem(
                      onTap: null,
                      child: const Text(
                        'v${Environment.appVersion}',
                        style: TextStyle(color: grey, fontWeight: FontWeight.w400),
                      )
                    ),
                  ];
                }))
          ],
        ),
        backgroundColor: white,
        body: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  push(context, OnsiteEnterMobileScreen());
                },
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: defaultCircularBorderRadius,
                      border: Border.all(width: 2, color: turquoise),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: turquoise,
                            borderRadius: defaultCircularBorderRadius,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            "assets/icons/person_add.svg",
                            color: white,
                            height: 50,
                          ),
                        ),
                        const Gap(defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Onsite Visitor Registration",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Issue Badges to Visitor",
                                style: const TextStyle(color: grey),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
      
              //-------------------------------
              GestureDetector(
                onTap: () {
                  push(
                      context,
                      ScanScreen(
                        scanType: ScanType.scanticket,
                      ));
                },
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: defaultCircularBorderRadius,
                      border: Border.all(width: 2, color: darkBlue),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: darkBlue,
                            borderRadius: defaultCircularBorderRadius,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            "assets/icons/issue.svg",
                            color: white,
                            height: 50,
                          ),
                        ),
                        const Gap(defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Issue Visitor Badge",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "For online ticket holder",
                                style: const TextStyle(color: grey),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
      
              //-----------------------
      
              GestureDetector(
                onTap: () {
                  push(context, ReadyToScanScreen());
                },
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: defaultCircularBorderRadius,
                      border: Border.all(width: 2, color: orange),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: orange,
                            borderRadius: defaultCircularBorderRadius,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            "assets/icons/verify.svg",
                            color: white,
                            height: 50,
                          ),
                        ),
                        const Gap(defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Badge Verification",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Verify the badges and ensure hassle-free entry",
                                style: const TextStyle(color: grey),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
      
              //-----------------------
      
              GestureDetector(
                onTap: () {
                  push(context, EnterMobileScreen());
                },
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: defaultCircularBorderRadius,
                      border: Border.all(width: 2, color: yellow),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: yellow,
                            borderRadius: defaultCircularBorderRadius,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            "assets/icons/support.svg",
                            color: white,
                            height: 50,
                          ),
                        ),
                        const Gap(defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Visitor Support",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Assist visitors in online ticketing or technical issues.",
                                style: const TextStyle(color: grey),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
      
              //-----------------------
      
              GestureDetector(
                onTap: () {
                  push(
                      context,
                      ScanScreen(
                        scanType: ScanType.exitScan,
                      ));
                },
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: defaultCircularBorderRadius,
                      border: Border.all(
                          width: 2,
                          color:
                              redBrown //                   <--- border width here
                          ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: redBrown,
                            borderRadius: defaultCircularBorderRadius,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            "assets/icons/logout.svg",
                            color: white,
                            height: 50,
                          ),
                        ),
                        const Gap(defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Scan at Exit",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Scan visitor badges at exit to know the time spent in event.",
                                style: const TextStyle(color: grey),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
      
              //--------------
              (role == 'volunteer_admin')
                  ? GestureDetector(
                      onTap: () {
                        push(
                            context,
                            ScanScreen(
                              scanType: ScanType.disconnect,
                            ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Container(
                          padding: const EdgeInsets.all(defaultPadding),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: defaultCircularBorderRadius,
                            border: Border.all(width: 2, color: bluedisconnect),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 100,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: bluedisconnect,
                                  borderRadius: defaultCircularBorderRadius,
                                ),
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  "assets/icons/disconnect.svg",
                                  color: white,
                                  height: 50,
                                ),
                              ),
                              const Gap(defaultPadding),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Disconnect",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Unlink badges for reuse",
                                      style: const TextStyle(color: grey),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    )
                  : SizedBox(
                      height: 1,
                    ),
      
              //-----------------------upgrade---------------------
              Visibility(
                visible: true,
                child: GestureDetector(
                  onTap: () {
                    push(
                        context,
                        ScanScreen(
                          scanType: ScanType.upgradeTicketDetail,
                        ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: defaultCircularBorderRadius,
                        border: Border.all(width: 2, color: blue),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 100,
                            width: 100,
                            decoration: BoxDecoration(
                              color: purple,
                              borderRadius: defaultCircularBorderRadius,
                            ),
                            alignment: Alignment.center,
                            child: Image.asset("assets/images/Briefcase.png",
                                height: 90),
                          ),
                          const Gap(defaultPadding),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Upgrade",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Upgrade to Business Pass for KISANBIZ",
                                  style: const TextStyle(color: grey),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              kIsWeb
                  ? Visibility(
                      visible: true,
                      child: GestureDetector(
                        onTap: () {
                          push(
                              context,
                              ScanScreen(
                                scanType: ScanType.printBadge,
                                isComingFromSupport: false,
                              ));
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Container(
                            padding: const EdgeInsets.all(defaultPadding),
                            decoration: BoxDecoration(
                              color: white,
                              borderRadius: defaultCircularBorderRadius,
                              border: Border.all(width: 2, color: faintBrown),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 100,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    color: faintBrown,
                                    borderRadius: defaultCircularBorderRadius,
                                  ),
                                  alignment: Alignment.center,
                                  child: Image.asset(
                                      "assets/images/print_badge.png",
                                      height: 70),
                                ),
                                const Gap(defaultPadding),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Print Badge",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Print Details on the Badge",
                                        style: const TextStyle(color: grey),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  : SizedBox(),
              (role == 'volunteer_admin')
                  ? kIsWeb
                      ? GestureDetector(
                          onTap: () {
                            push(context, TeamBadgeEnterMobileScreen());
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Container(
                              padding: const EdgeInsets.all(defaultPadding),
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: defaultCircularBorderRadius,
                                border: Border.all(width: 2, color: turquoise),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 100,
                                    width: 100,
                                    decoration: BoxDecoration(
                                      color: turquoise,
                                      borderRadius: defaultCircularBorderRadius,
                                    ),
                                    alignment: Alignment.center,
                                    child: SvgPicture.asset(
                                      "assets/icons/person_add.svg",
                                      color: white,
                                      height: 50,
                                    ),
                                  ),
                                  const Gap(defaultPadding),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Kisan Team",
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          "Issue Badges to Kisan Team Member",
                                          style: const TextStyle(color: grey),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        )
                      : SizedBox()
                  : SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}
