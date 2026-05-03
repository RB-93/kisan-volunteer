import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';



import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import 'widget/app_colors.dart';


class BadgeScanError extends StatefulWidget {
  const BadgeScanError({super.key, required this.badgeScanAction});

  final BadgeScanAction badgeScanAction;

  @override
  State<BadgeScanError> createState() => _BadgeScanErrorState();
}

class _BadgeScanErrorState extends State<BadgeScanError> {
  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      asyncPop();
    }
  }

  asyncPop() async {
    await Future.delayed(Duration(seconds: 1));

    pop(context);
  }

  String get text {
    switch (widget.badgeScanAction) {
      case BadgeScanAction.badgefailed:
        return 'Badge Scan Failed';
      case BadgeScanAction.badgenotfound:
        return 'Badge not Found';
      case BadgeScanAction.badgefound:
        return 'Badge Found';

      case BadgeScanAction.ticketFailed:
        return 'Ticket Scan Failed';
      case BadgeScanAction.ticketNotFound:
        return 'Ticket not Found';
      case BadgeScanAction.ticketFound:
        return 'Ticket Found';
      case BadgeScanAction.invalidBadge:
        return 'Invalid Badge';
      case BadgeScanAction.badgeAlreadyIsued:
        return 'Badge Already Issued';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
          backgroundColor: red,
          appBar: AppBar(
            leading: !kIsWeb
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: white,
                    ),
                    onPressed: () {
                      pop(context);
                    },
                  )
                : SizedBox(),
            backgroundColor: red,
          ),
          body: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),
    );
  }
}
