import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class IssueResultScreen extends StatefulWidget {
  const IssueResultScreen(
      {super.key, required this.issueType, this.issuedColorType});

  final IssueType issueType;
  final issuedColorType;

  @override
  State<IssueResultScreen> createState() => _IssueResultScreenState();
}

class _IssueResultScreenState extends State<IssueResultScreen> {
  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 3), () async {
      if (widget.issueType == IssueType.issued ||
          widget.issueType == IssueType.upgradeBadgeIssue ||
          widget.issueType == IssueType.scan) {
        if (widget.issueType == IssueType.scan) {
          pop(context);
          pop(context);
        } else {
          prefs = await SharedPreferences.getInstance();
          var isImageUploaded = prefs.getString('isImageUpload');
          if (isImageUploaded == 'true') {
            await prefs.setString('isImageUpload', 'false');
            pop(context);
            pop(context);
            pop(context);
            pop(context);
          } else {
            pop(context);
            pop(context);
            pop(context);
          }
        }
      } else {
        pop(context);
      }
    });
  }

  String get titleIssueOnline {
    if (widget.issueType == IssueType.upgradeBadgeIssue) {
      return 'Visitor Badge Upgraded successfully.';
    } else {
      if (widget.issuedColorType == "exhibitor") {
        return 'Exhibitor Badge Issued Successfully.';
      } else if (widget.issuedColorType == "multi_entry") {
        return 'Multi Entry Badge issued successfully.';
      } else if (widget.issuedColorType == "onsite_multi_entry") {
        return 'Multi Entry Badge issued successfully.';
      } else if (widget.issuedColorType == "first_day_single_entry") {
        return '1st day Badge issued successfully.';
      } else if (widget.issuedColorType == "biz_pass") {
        return 'Business Badge issued successfully.';
      } else if (widget.issuedColorType == "onsite_biz_pass") {
        return 'Business Badge issued successfully.';
      } else if (widget.issuedColorType == "disconnect") {
        return 'Disconnect Badge issued successfully.';
      } else if (widget.issuedColorType == "single_entry" ||
          widget.issuedColorType == "onsite_single_entry") {
        return 'Single Entry Badge issued successfully.';
      } else if (widget.issuedColorType == "child_single_entry") {
        return 'Child Badge issued successfully.';
      } else if (widget.issuedColorType == "onsite_child_single_entry") {
        return 'Child Badge issued successfully.';
      } else {
        return 'Badge issued successfully.';
      }
    }
  }

  Color get colorIssueOnline {
    if (widget.issueType == IssueType.upgradeBadgeIssue) {
      return darkGreen;
    } else {
      if (widget.issuedColorType == "exhibitor") {
        return brown;
      } else if (widget.issuedColorType == "multi_entry" ||
          widget.issuedColorType == "onsite_multi_entry") {
        return multientryColor;
      } else if (widget.issuedColorType == "first_day_single_entry") {
        return orange;
      } else if (widget.issuedColorType == "biz_pass") {
        return darkBlue;
      } else if (widget.issuedColorType == "onsite_biz_pass") {
        return darkBlue;
      } else if (widget.issuedColorType == "disconnect") {
        return bluedisconnect;
      } else if (widget.issuedColorType == "single_entry" ||
          widget.issuedColorType == "onsite_single_entry") {
        return darkGreen;
      } else if (widget.issuedColorType == "child_single_entry") {
        return lightPink;
      } else if (widget.issuedColorType == "onsite_child_single_entry") {
        return lightPink;
      } else {
        return darkGreen;
      }
    }
  }

  String get titleText {
    switch (widget.issueType) {
      case IssueType.scan:
        return 'Visitor Entry successfully';
      case IssueType.scanFailed:
        return 'Visitor Entry Failed';
      case IssueType.ticketUsed:
        return 'Ticket used, Cannot issued another badge';
      case IssueType.issued:
        return titleIssueOnline;
      case IssueType.badgeAlreadyIsued:
        return 'Badge already issued';
      case IssueType.disconnectBadgeSuccess:
        return 'Badge disconnected successfully.';
      case IssueType.disconnectBadgeFailure:
        return 'Invalid Badge code';
      case IssueType.disconnectAlreadyUsed:
        return 'Badge code already disconnected.';
      case IssueType.disconnectInvalid:
        return 'This is a BLANK badge. No ticket connected.';
      case IssueType.failed:
        return 'Badge Issue Failed';
      case IssueType.notTicketNumber:
        return 'Not any ticket on this number';
      case IssueType.upgradeBadgeIssue:
        return 'Visitor Badge Upgraded Successfully';
      case IssueType.none:
        throw UnimplementedError();
    }
  }

  String get subtitleText {
    switch (widget.issueType) {
      case IssueType.scan:
        return 'Please let the visitor pass';
      case IssueType.scanFailed:
        return 'Something went wrong';
      case IssueType.ticketUsed:
        return 'One day Entry';
      case IssueType.issued:
        return 'Please handover the badge to the visitor.';
      case IssueType.badgeAlreadyIsued:
        return 'Please use another badge';
      case IssueType.failed:
        return 'Something went wrong';
      case IssueType.upgradeBadgeIssue:
        return '';
      case IssueType.disconnectBadgeSuccess:
        return '';
      case IssueType.disconnectBadgeFailure:
        return '';
      case IssueType.disconnectAlreadyUsed:
        return '';
      case IssueType.disconnectInvalid:
        return '';
      case IssueType.notTicketNumber:
        return '';
      case IssueType.none:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: (widget.issueType == IssueType.issued)
          ? colorIssueOnline
          : (widget.issueType == IssueType.upgradeBadgeIssue)
              ? darkGreen
              : (widget.issueType == IssueType.scan)
                  ? darkGreen
                  : (widget.issueType == IssueType.disconnectBadgeSuccess)
                      ? darkGreen
                      : (widget.issueType == IssueType.disconnectInvalid)
                          ? bluedisconnect
                          : red,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 300, maxWidth: 300),
                width: screenWidth / 2,
                height: screenWidth / 2,
                child: FittedBox(
                  child: Icon(
                    widget.issueType == IssueType.issued ||
                            widget.issueType == IssueType.scan ||
                            widget.issueType == IssueType.upgradeBadgeIssue
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: white,
                    //  size: screenWidth / 2,
                  ),
                ),
              ),
              // Text(widget.issueType.toString()),
              Text(
                titleText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: white, fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const Gap(defaultPadding),
              Text(
                subtitleText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: white,
                ),
              ),
              const Gap(defaultPadding),
              InkWell(
                onTap: () async {
                  if (widget.issueType == IssueType.issued ||
                      widget.issueType == IssueType.upgradeBadgeIssue ||
                      widget.issueType == IssueType.scan) {
                    if (widget.issueType == IssueType.scan) {
                      pop(context);
                      pop(context);
                    } else {
                      prefs = await SharedPreferences.getInstance();
                      var isImageUploaded = prefs.getString('isImageUpload');
                      if (isImageUploaded == 'true') {
                        await prefs.setString('isImageUpload', 'false');
                        pop(context);
                        pop(context);
                        pop(context);
                        pop(context);
                      } else {
                        pop(context);
                        pop(context);
                        pop(context);
                      }
                    }
                  } else {
                    pop(context);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                  alignment: Alignment.center,
                  width: double.maxFinite,
                  decoration: BoxDecoration(
                      color: white, borderRadius: BorderRadius.circular(5)),
                  child: Text(
                    widget.issueType == IssueType.issued ||
                            widget.issueType == IssueType.scan ||
                            widget.issueType == IssueType.upgradeBadgeIssue
                        ? 'Next'
                        : 'Back',
                    style: TextStyle(
                      color: widget.issueType == IssueType.issued ||
                              widget.issueType == IssueType.scan ||
                              widget.issueType == IssueType.upgradeBadgeIssue
                          ? colorIssueOnline
                          : red,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
