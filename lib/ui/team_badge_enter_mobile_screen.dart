import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../bloc/profile_details/profile_details_bloc.dart';
import '../constant/constant.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import '../model/prefill_user.dart';
import 'onsite_form_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

final TextEditingController _onsiteMobileController = TextEditingController();

class TeamBadgeEnterMobileScreen extends StatefulWidget {
  const TeamBadgeEnterMobileScreen({super.key});

  @override
  State<TeamBadgeEnterMobileScreen> createState() =>
      _TeamBadgeEnterMobileScreenState();
}

class _TeamBadgeEnterMobileScreenState
    extends State<TeamBadgeEnterMobileScreen> {
  bool loading = false;
  bool? isCheckboxCheck = true;
  bool isCheckboxUncheck = false;
  bool _isHandlingSuccess = false; // guard flag

  DateTime today = DateTime.now();
  final formkey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // For this screen, we always want kisan_team
    selectedTypeCode = "kisan_team";
  }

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

            // Navigate to OnsiteFormScreen with or without prefill
            if (user.firstName == "" || user.city == "") {
              await push(
                context,
                OnsiteFormScreen(
                  ticketType: selectedTypeCode,
                  mobile: _onsiteMobileController.text,
                ),
              );
            } else {
              await push(
                context,
                OnsiteFormScreen.prefil(
                  user: user,
                  mobile: _onsiteMobileController.text,
                  ticketType: selectedTypeCode,
                ),
              );
            }

            // After coming back from OnsiteFormScreen
            // We clear only mobile and profile details.
            // DO NOT clear selectedTypeCode here, otherwise
            // the camera section condition fails on next time.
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
                  ? const PreferredSize(
                      preferredSize: Size.fromHeight(5),
                      child: LinearProgressIndicator(),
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
              actions: const <Widget>[],
              title: const Text(
                'Team Registration',
                style: TextStyle(
                  color: black,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter Mobile Number',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(defaultPadding),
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
                      style: const TextStyle(
                        fontSize: 20,
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 1.0,
                          ),
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(15),
                          child: Text('🇮🇳+91 '),
                        ),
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
                  const SizedBox(height: 20),
                  const Spacer(),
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
                            // Avoid double tap calls
                            if (loading) return;
          
                            // Call API
                            getMobileDetails(selectedTypeCode!);
                          });
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              defaultBorderRadiusVal,
                            ),
                          ),
                        ),
                        child: const Text('NEXT'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
    } catch (e) {
      showSnack(context, 'Something went wrong');
    }

    setState(() {
      loading = false;
    });
  }
}
