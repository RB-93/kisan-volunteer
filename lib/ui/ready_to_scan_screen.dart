
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';


import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import 'scan_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class ReadyToScanScreen extends StatelessWidget {
  const ReadyToScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: orange,
        appBar: AppBar(
          backgroundColor: orange,
          leading: IconButton(
              onPressed: () {
                pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: white,
              )),
          title: const Text(
            'Verification',
            style: TextStyle(color: white),
          ),
        ),
        body: Center(
          child: Card(
            margin: const EdgeInsets.all(defaultPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Gap(defaultPadding),
                const Text(
                  'Ready to Scan?',
                  style: TextStyle(
                    fontSize: 20,
                    color: dune,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Gap(defaultPadding * 2),
                SvgPicture.asset('assets/icons/scan.svg'),
                const Gap(defaultPadding * 2),
                const Text(
                  'Scan the QR code\nprinted on the badges\nto verify the visitors.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: grey),
                ),
                const Gap(defaultPadding * 2),
                InkWell(
                  onTap: () {
                    push(
                        context,
                        ScanScreen(
                          scanType: ScanType.verifybadge,
                          isComingFromSupport: false,
                        ));
                  },
                  child: Container(
                    margin: const EdgeInsets.all(defaultPadding),
                    padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                    alignment: Alignment.center,
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                        color: dune, borderRadius: BorderRadius.circular(5)),
                    child: const Text(
                      'Yes. Start Scanning',
                      style: TextStyle(
                        color: white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
