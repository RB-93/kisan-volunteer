import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:welcome_flutter/constant/Environment.dart';

import '../bloc/event_details/event_details_bloc.dart';
import '../bloc/login/login_bloc.dart';
import '../constant/helper/navigation.dart';
import 'homescreen.dart';
import 'widget/SpinKitThreeBounce.dart';
import 'widget/app_colors.dart';
import 'widget/constro_curves.dart';
import 'widget/measurements.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final TextEditingController mobileController = TextEditingController();
    final TextEditingController passController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    return BlocConsumer<LoginBloc, LoginState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          setState(() {
            isLoading = false;
          });
          if (state.status == Status.success) {
            context.read<EventDetailsBloc>().add(EventDetailsEvent());
            replace(context, const HomeScreen());
          }
          if (state.status == Status.error && state.errorMsg.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.errorMsg),
            ));
          }
        },
        builder: (context, state) {
          final isLoading = state.status == Status.loading;
          return SafeArea(
            top: false,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const KisanCurves(),
                    const Gap(defaultPadding),
                    isLoading
                        ? _loadingContent()
                        : _loginContent(
                            formKey, mobileController, passController),
                  ],
                ),
              ),
            ),
          );
        });
  }

  Widget _loadingContent() {
    return const Column(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: darkGreen,
          size: 150,
        ),
        Gap(defaultPadding * 2),
        SpinKitThreeBounce(
          color: darkGreen,
          size: 30,
        ),
        Gap(defaultPadding * 2),
        Text(
          'Please wait.\nLogging into\nyour account',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: darkGreen,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        )
      ],
    );
  }

  Widget _loginContent(
    GlobalKey<FormState> formKey,
    TextEditingController mobile,
    TextEditingController pass,
  ) {
    return Column(
      children: [
        Container(
            margin: const EdgeInsets.only(top: 8),
            height: 100,
            // width: 100,
            child: SizedBox(
              height: 130,
              width: 130,
              child: SvgPicture.asset("assets/images/logo_green.svg"),
            )),
        Container(
          margin: const EdgeInsets.all(defaultPadding),
          padding: const EdgeInsets.all(defaultPadding),
          decoration: BoxDecoration(
              border: Border.all(
            width: 1,
            color: black,
          )),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Volunteer Login',
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const Gap(defaultPadding * 2),
                TextFormField(
                  controller: mobile,
                  decoration: const InputDecoration(labelText: 'Mobile number'),
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.number,
                  onFieldSubmitted: (_) {
                    loginClicked(formKey, mobile.text, pass.text);
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Mobile number required';
                    }

                    if (value.length != 10) {
                      return 'Mobile number should be 10 digits';
                    }
                    return null;
                  },
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(10),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                const Gap(defaultPadding),
                TextFormField(
                  controller: pass,
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    // if (value.length != 10) {
                    //   return 'Password number should be 10 digits';
                    // }
                    return null;
                  },
                  //keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.go,
                  obscureText: true,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(25),
                  ],
                  onFieldSubmitted: (_) {
                    loginClicked(formKey, mobile.text, pass.text);
                  },
                ),
                const Gap(defaultPadding * 3),
                InkWell(
                  onTap: () async {
                    loginClicked(formKey, mobile.text, pass.text);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: defaultPadding),
                    alignment: Alignment.center,
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                        color: darkGreen,
                        borderRadius: BorderRadius.circular(5)),
                    child: BlocBuilder<LoginBloc, LoginState>(
                      builder: (context, state) {
                        if (state.status == Status.loading) {
                          return const CircularProgressIndicator(
                            color: white,
                          );
                        }
                        return const Text(
                          'LOGIN',
                          style: TextStyle(
                            color: white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        );
                      },
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
        const Gap(defaultPadding * 2),
        const Text(
          'Powered by',
          style: TextStyle(color: black),
        ),
        const Gap(defaultPadding / 2),
        Image.asset(
          'assets/images/greenpass_logo.png',
          height: 50,
        ),
        const Gap(defaultPadding * 2),
        Text(
          // 'v${ref.read(versionProvider)}',
         "v${Environment.appVersion}",
          style: const TextStyle(color: grey),
        )
      ],
    );
  }

  loginClicked(
      GlobalKey<FormState> formKey, String mobile, String password) async {
    if (formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      context
          .read<LoginBloc>()
          .add(LoginRequested(mobile: mobile, pass: password));
    }
  }
}
