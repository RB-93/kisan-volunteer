import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:riverpod/riverpod.dart';

import '../bloc/profile_details/profile_details_bloc.dart';
import '../constant/constant.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import '../model/prefill_user.dart';
import 'onsite_form_screen.dart';
import 'scan_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

final TextEditingController _onsiteMobileController = TextEditingController();

class OnsiteEnterMobileScreen extends StatefulWidget {
  const OnsiteEnterMobileScreen({
    super.key,
  });

  @override
  State<OnsiteEnterMobileScreen> createState() =>
      _OnsiteEnterMobileScreenState();
}

class _OnsiteEnterMobileScreenState extends State<OnsiteEnterMobileScreen> {
  bool loading = false;
  bool? _checked = true;
  bool? isCheckboxCheck = true;
  bool isCheckboxUncheck = false;
  int _selectedIndex = -1;
  bool _isHandlingSuccess = false; // guard flag

  // Function to handle tap
  void _onContainerTap(int index) {
    setState(() {
      _selectedIndex = index;
      if (_selectedIndex == 0) {
        setState(() {
          selectedTypeCode = "single_entry";
        });
      } else if (_selectedIndex == 1) {
        setState(() {
          selectedTypeCode = "multi_entry";
        });
      } else if (_selectedIndex == 2) {
        setState(() {
          selectedTypeCode = "biz_pass";
        });
      } else if (_selectedIndex == 3) {
        setState(() {
          selectedTypeCode = "child_single_entry";
        });
      }

      print(selectedTypeCode);
    });
  }

  DateTime today = DateTime.now();

  // Conference dates
  final DateTime firstDayConference = DateTime(2024, 12, 12);
  final DateTime secondDayConference = DateTime(2024, 12, 13);
  final DateTime thirdDayConference = DateTime(2024, 12, 14);

  final formkey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    bool shouldPop = true;
    return WillPopScope(
      onWillPop: () async {
        setState(() {
          _onsiteMobileController.clear();
          selectedTypeCode = "";
        });
        return shouldPop;
      },
      child: BlocListener<ProfileDetailsBloc, ProfileDetailsState>(
        listenWhen: (previous, current) =>
            previous.status != current.status, // only when status changes
        listener: (context, state) async {
          if (state.status == ProfileStatus.success &&
              !_isHandlingSuccess &&
              _onsiteMobileController.text.isNotEmpty) {
            _isHandlingSuccess = true;

            final user = PrefillUser(
              firstName: state.firstName,
              lastnName: state.lastName,
              state: state.state,
              city: state.city,
            );

            if (user.firstName == "" || user.city == "") {
              await push(
                context,
                OnsiteFormScreen(
                  ticketType: selectedTypeCode,
                  mobile: _onsiteMobileController.text,
                ),
              );
              selectedTypeCode = "";
              _onsiteMobileController.clear();
            } else {
              await push(
                context,
                OnsiteFormScreen.prefil(
                  user: user,
                  mobile: _onsiteMobileController.text,
                  ticketType: selectedTypeCode,
                ),
              );
              selectedTypeCode = "";
            }
            selectedTypeCode = "";
            _onsiteMobileController.clear();
            context.read<ProfileDetailsBloc>().add(
                  ResetProfileDetails(_onsiteMobileController.text),
                );

            _isHandlingSuccess = false;
          }
        },
        child: SafeArea(
          top: false,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: white,
              bottom: loading
                  ? PreferredSize(
                      child: LinearProgressIndicator(),
                      preferredSize: Size.fromHeight(5),
                    )
                  : null,
              leading: IconButton(
                icon: Image.asset("assets/images/arrow_back.png"),
                onPressed: () {
                  selectedTypeCode = "";
                  pop(context);
                  _onsiteMobileController.clear();
                },
              ),
              actions: <Widget>[
                InkWell(
                  onTap: () async {
                    await push(
                        context,
                        ScanScreen(
                          scanType: ScanType.scanticket,
                        ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green),
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            "assets/images/scan.png",
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Scan",
                            style: TextStyle(
                                color: white, fontWeight: FontWeight.w600),
                          ),
                          SizedBox(
                            width: 10,
                          )
                        ],
                      ),
                    ),
                  ),
                )
              ],
              title: Text(
                'Visitor Registration',
                style: TextStyle(
                    color: black, fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter Mobile Number',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Gap(defaultPadding),
                  Form(
                    key: formkey,
                    child: TextFormField(
                      controller: _onsiteMobileController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      onFieldSubmitted: (_) {
                        getMobileDetails(selectedTypeCode!);
                      },
                      style: TextStyle(
                        fontSize: 20,
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.black,
                              width: 1.0), // Default border color
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Colors.black,
                              width: 1.0), // Color when the field is focused
                        ),
                        prefixIcon: Padding(
                            padding: EdgeInsets.all(15),
                            child: Text('🇮🇳+91 ')),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Mobile number is required';
                        }

                        if (val.trim().length != 10) {
                          return 'Mobile number should be 10 digits';
                        }

                        if (val.startsWith('0')) {
                          return 'Mobile number cannot start with 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //whatsappConsent(),
                      // SizedBox(
                      //   height: 20,
                      // ),
                      DottedLine(),
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        'Select ticket type',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Container 1
                              Flexible(
                                child: GestureDetector(
                                  onTap: () => _onContainerTap(0),
                                  child: Container(
                                    margin: const EdgeInsets.all(15.0),
                                    padding: const EdgeInsets.all(10.0),
                                    decoration: BoxDecoration(
                                      color: _selectedIndex == 0
                                          ? lightGreen
                                          : Colors.white,
                                      border: Border.all(
                                        color: _selectedIndex == 0
                                            ? Colors.green
                                            : Colors.black, // Highlight border
                                      ),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          "assets/images/leaf.png",
                                          height: 25,
                                          width: 30,
                                        ),
                                        SizedBox(
                                            width:
                                                10), // Spacing between image and text
                                        Expanded(
                                          child: Text(
                                            "Single Entry",
                                            style: TextStyle(
                                              color: _selectedIndex == 0
                                                  ? darkGreen
                                                  : Colors.black,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Container 2
                              Flexible(
                                child: GestureDetector(
                                  onTap: () => _onContainerTap(1),
                                  child: Container(
                                    margin: const EdgeInsets.all(15.0),
                                    padding: const EdgeInsets.all(10.0),
                                    decoration: BoxDecoration(
                                      color: _selectedIndex == 1
                                          ? faintBrown
                                          : Colors.white,
                                      border: Border.all(
                                        color: _selectedIndex == 1
                                            ? Colors.brown
                                            : Colors.black, // Highlight border
                                      ),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          "assets/images/brown_leaf.png",
                                          height: 25,
                                          width: 30,
                                        ),
                                        SizedBox(
                                            width:
                                                10), // Spacing between image and text
                                        Expanded(
                                          child: Text(
                                            "All Days Pass",
                                            style: TextStyle(
                                              color: _selectedIndex == 1
                                                  ? brown
                                                  : Colors.black,
                                              fontWeight: _selectedIndex == 1
                                                  ? FontWeight.bold
                                                  : FontWeight.w300,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Container 3
                              // Flexible(
                              //   child: GestureDetector(
                              //     onTap: () => _onContainerTap(2),
                              //     child: Container(
                              //       margin: const EdgeInsets.all(15.0),
                              //       padding: const EdgeInsets.all(10.0),
                              //       decoration: BoxDecoration(
                              //         color: _selectedIndex == 2
                              //             ? lightBlue
                              //             : Colors.white,
                              //         border: Border.all(
                              //           color: _selectedIndex == 2
                              //               ? Colors.blue
                              //               : Colors.black, // Highlight border
                              //         ),
                              //         borderRadius: BorderRadius.circular(5),
                              //       ),
                              //       child: Row(
                              //         crossAxisAlignment:
                              //             CrossAxisAlignment.start,
                              //         children: [
                              //           Image.asset(
                              //             "assets/images/business.png",
                              //             height: 25,
                              //             width: 30,
                              //           ),
                              //           SizedBox(
                              //               width:
                              //                   10), // Spacing between image and text
                              //           Expanded(
                              //             child: Text(
                              //               "Business Pass",
                              //               style: TextStyle(
                              //                 color: _selectedIndex == 2
                              //                     ? blue
                              //                     : Colors.black,
                              //                 fontWeight: _selectedIndex == 2
                              //                     ? FontWeight.bold
                              //                     : FontWeight.w300,
                              //                 fontSize: 13,
                              //               ),
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //   ),
                              // ),
                              // Container 4
                              Flexible(
                                child: GestureDetector(
                                  onTap: () => _onContainerTap(3),
                                  child: Container(
                                    //  width: MediaQuery.of(context).size.width *
                                    //       0.467, // Set width to 40% of screen width
                                    margin: const EdgeInsets.all(15.0),
                                    padding: const EdgeInsets.all(10.0),
                                    decoration: BoxDecoration(
                                      color: _selectedIndex == 3
                                          ? faintYellow
                                          : Colors.white,
                                      border: Border.all(
                                        color: _selectedIndex == 3
                                            ? brown
                                            : Colors.black, // Highlight border
                                      ),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          "assets/images/child.png",
                                          height: 25,
                                          width: 30,
                                        ),
                                        SizedBox(
                                            width:
                                                10), // Spacing between image and text
                                        Expanded(
                                          child: Text(
                                            "Child ticket",
                                            style: TextStyle(
                                              color: _selectedIndex == 3
                                                  ? brown
                                                  : Colors.black,
                                              fontWeight: _selectedIndex == 3
                                                  ? FontWeight.bold
                                                  : FontWeight.w300,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              Flexible(
                                child: Container(),
                              ),
                            ],
                          ),
                        ],
                      )
                    ],
                  ),

                  Spacer(),
                  BlocBuilder<ProfileDetailsBloc, ProfileDetailsState>(
                    builder: (context, state) {
                      if (state.status == ProfileStatus.loading) {
                        return const CircularProgressIndicator(
                          color: white,
                        );
                      }
                      return FilledButton(
                          onPressed: () {
                            setState(() {
                              _selectedIndex = -1;

                              // Validate ticket type
                              if (selectedTypeCode == null ||
                                  selectedTypeCode!.trim().isEmpty) {
                                showSnack(context, 'Please select ticket type');
                                return;
                              }

                              // Avoid double tap calls
                              if (loading) return;

                              // Call API
                              getMobileDetails(selectedTypeCode!);
                            });
                          },
                          style: FilledButton.styleFrom(
                              minimumSize: Size.fromHeight(50),
                              backgroundColor: black,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      defaultBorderRadiusVal))),
                          child: Text('NEXT'));
                    },
                  ),
                  // SizedBox(
                  //   height: 20,
                  // )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget whatsappConsent() {
    return CheckboxListTile(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Receive OTP & updates on WhatsApp',
            style: TextStyle(fontSize: 10),
          ),
          Image.asset("assets/images/whatsapp.png")
        ],
      ),
      value: _checked,
      activeColor: green,
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (checked) {
        setState(() => _checked = checked);
        if (_checked!) {
          isCheckboxCheck = _checked;
          isCheckboxUncheck = false;
        } else {
          isCheckboxUncheck = true;
          isCheckboxCheck = false;
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultPadding),
                  ),
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  child: Stack(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.only(
                            left: defaultPadding,
                            top: defaultRadialVal + defaultPadding,
                            right: defaultPadding,
                            bottom: defaultPadding),
                        margin: const EdgeInsets.only(top: defaultRadialVal),
                        decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(defaultRadialVal),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(0, 10),
                                  blurRadius: 10),
                            ]),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Text(
                              "Are you Sure?",
                              style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            const Text(
                              "You will not receive any future updates, alerts and notifications on WhatsApp",
                              style: TextStyle(fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            const Text(
                              "Do you really want to opt-out?",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(
                              height: 22,
                            ),
                            const Divider(),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: MaterialButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  //  child: Text(widget.text,style: TextStyle(fontSize: 18),)
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        MaterialButton(
                                            color: Colors.white,
                                            onPressed: () {
                                              setState(() => _checked = true);
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text(
                                              'Cancel',
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )),
                                        const SizedBox(
                                            height: 40,
                                            child: VerticalDivider(
                                                color: Colors.grey)),
                                        MaterialButton(
                                            color: Colors.white,
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text('Yes,Confirm',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ))),
                                      ])),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              });
        }
      },
    );
  }

  void getMobileDetails(String selectedTypeCode) async {
    if (!formkey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      loading = true;
    });

    try {
      context
          .read<ProfileDetailsBloc>()
          .add(ProfileDetailsEvent(_onsiteMobileController.text));
      // final user = await ref
      //     .read(scanProvider)
      //     .getUserWithMobile(ref.read(onsiteMobileController).text);

      // if (user == null) {
      //   await push(
      //       context,
      //       OnsiteFormScreen(
      //         ticketType: selectedTypeCode,
      //         mobile: ref.read(onsiteMobileController).text,
      //       ));
      //   ref.watch(onsiteMobileController).clear();
      // } else {
      //   await push(
      //       context,
      //       OnsiteFormScreen.prefil(
      //         user: user,
      //         mobile: ref.read(onsiteMobileController).text,
      //         ticketType: selectedTypeCode,
      //       ));
      //   ref.watch(onsiteMobileController).clear();
      // }
    } catch (e) {
      showSnack(context, 'Something went wrong');
    }

    setState(() {
      loading = false;
    });
  }
}
