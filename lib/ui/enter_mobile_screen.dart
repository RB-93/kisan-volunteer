import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';

import '../bloc/support/support_bloc.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import 'support_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class EnterMobileScreen extends StatefulWidget {
  const EnterMobileScreen({super.key});

  @override
  State<EnterMobileScreen> createState() => _EnterMobileScreenState();
}

class _EnterMobileScreenState extends State<EnterMobileScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController mobileController = TextEditingController();

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: yellow,
          leading: IconButton(
              onPressed: () {
                pop(context);
              },
              icon: const Icon(Icons.arrow_back_ios_rounded)),
          title: const Text('Visitor Support'),
        ),
        body: Center(
          child: !isLoading
              ? Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Form(
                          key: _formKey,
                          child: TextFormField(
                            autofocus: true,
                            controller: mobileController,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(16),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.go,
                            onFieldSubmitted: (_) {
                              mobileEntered();
                            },
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Mobile number cannot be empty';
                              }
      
                              if (val.length < 6 || val.length > 16) {
                                return 'Enter a valid mobile number';
                              }
      
                              if (val.startsWith('0')) {
                                return 'Mobile number cannot start with 0';
                              }
      
                              return null;
                            },
                            decoration: const InputDecoration(
                                hintText: 'Enter visitor Mobile number',
                                hintStyle: TextStyle(
                                  fontWeight: FontWeight.w200,
                                )),
                          ),
                        ),
                        const Gap(defaultPadding),
                        InkWell(
                          onTap: mobileEntered,
                          child: Container(
                            padding: const EdgeInsets.all(defaultPadding),
                            decoration: BoxDecoration(
                              color: yellow,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'NEXT',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                          ),
                        )
                      ]),
                )
              : const SpinKitFadingFour(
                  color: yellow,
                ),
        ),
      ),
    );
  }

  mobileEntered() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      context
          .read<SupportBloc>()
          .add(GetSupport(mobile: mobileController.text));

      var supportState = await context.read<SupportBloc>().stream.firstWhere(
          (state) =>
              state.status == SupportStatus.success ||
              state.status == SupportStatus.error);

      if (supportState.status == SupportStatus.success) {
        var mobileNumber = mobileController.text.toString();
        if (supportState.supportResponseType == SupportResponseType.success) {
          await push(context, SupportScreen(mobileNumber: mobileNumber));
          setState(() {
            isLoading = false;
          });
        } else if (supportState.status == SupportResponseType.empty) {
          showSnack(context, 'No Data found for ${mobileController.text}');
          setState(() {
            isLoading = false;
          });
        } else {
          showSnack(
              context, supportState.errorMessage ?? 'Something went wrong');
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }
}
