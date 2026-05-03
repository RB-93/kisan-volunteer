import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/image_picker/image_picker_bloc.dart';
import '../bloc/markAttended/mark_attended_bloc.dart';
import '../bloc/support/support_bloc.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import '../model/ticket_data.dart';
import '../model/visit_log.dart';
import '../service/ticket_pdf_service.dart';
import 'issue_result_screen.dart';
import 'scan_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class TicketDetailsScreen extends StatefulWidget {
  const TicketDetailsScreen({
    super.key,
    required this.data,
    required this.scanningType,
    required this.isVIP,
  });
  final TicketData data;

  final ScanningType scanningType;

  final bool isVIP;

  @override
  State<TicketDetailsScreen> createState() => _TicketDState();
}

class _TicketDState extends State<TicketDetailsScreen> {
  late TicketData data;

  late ScanningType scanningType;

  DateTime? timeexit;
  DateTime? timeentry;
  String? firstName;

  String? imageUrl;

  String? ticketType;

  String? ticketCode;

  String? lastName;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    data = widget.data;
    scanningType = widget.scanningType;

    setSelectedImage();
    // initChildticket();
  }

  Color get foregroundColor {
    if (data.isMultiEntry && data.is_child!) {
      return black;
    } else if (data.isVisitor) {
      return white;
    } else if (data.isExhibitor) {
      return white;
    } else if (data.is1stDayPass) {
      return orange;
    } else if (data.is_child!) {
      return white;
    } else if (data.stdInviteByExibitor) {
      return white;
    } else {
      return white;
    }
  }

  Color get backgroundColor {
    if (data.isVisitor) {
      return darkGreen;
    } else if (data.is_child!) {
      return lightPink;
    } else if (data.isMultiEntry) {
      return multientryColor;
    } else if (data.isExhibitor) {
      return brown;
    } else if (data.stdInviteByExibitor) {
      return darkGreen;
    } else if (data.is1stDayPass) {
      return orange1;
    } else if (data.isChildEntry) {
      return blue;
    } else if (data.isBizPass) {
      return blue;
    } else {
      return darkGreen;
    }
  }

  String? uploadedImage;
  String? selectedImage;

  setNetworkImage(String img) {
    uploadedImage = img;

    setSelectedImage();
  }

  setSelectedImage() {
    if (uploadedImage != null) {
      selectedImage = uploadedImage!;
    } else if (data.image != null && data.image!.isNotEmpty) {
      selectedImage = data.image!;
    } else {
      selectedImage = null;
    }
    setState(() {});
  }

  initChildticket() async {
    if (data.is_child!) {
      setState(() {
        isLoading = true;
        firstName = null;
        lastName = null;
        imageUrl = null;
        ticketType = null;
        ticketCode = null;
      });

      String? mobileNumber;
      if (data.mobile.startsWith("+91")) {
        mobileNumber = data.mobile.substring(3);
        print("Mobile Number: $mobileNumber");
      } else {
        print("The number does not have a +91 prefix.");
        setState(() {
          isLoading = false;
        });
        return;
      }

      context.read<SupportBloc>().add(GetSupport(mobile: mobileNumber));

      final supportState = await context.read<SupportBloc>().stream.firstWhere(
            (state) =>
                state.status == SupportStatus.success ||
                state.status == SupportStatus.error,
          );

      if (!mounted) return;

      if (supportState.status == SupportStatus.success) {
        if (supportState.supportResponseType == SupportResponseType.success) {
          final ticketData = supportState.tickets!.first;

          setState(() {
            firstName = ticketData.name ?? '';
            lastName = ''; // or ticketData.lastName ?? ''
            imageUrl = ticketData.image; // keep null if not present
            ticketType = ticketData.ticketTypeCode;
            ticketCode = ticketData.ticketTypeCode; // adjust field
            isLoading = false;
          });
        } else if (supportState.supportResponseType ==
            SupportResponseType.empty) {
          setState(() {
            isLoading = false;
          });
        } else {
          showSnack(context, 'Something went wrong');
          setState(() {
            isLoading = false;
          });
        }
      } else {
        showSnack(context, 'Something went wrong');
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future imageIconPress() async {
    context.read<ImageBloc>().add(UploadImageEvent(userId: data.userId!));
  }

  @override
  Widget build(BuildContext context) {
    final deviceWidth = MediaQuery.of(context).size.width;

    try {
      if (data.attended!.length != 0) {
        var lenght = data.attended!.length;
        timeexit = data.attended![lenght - 1].exitTime;
        timeentry = data.attended![lenght - 1].entryTime;
      }
    } catch (e) {}

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: backgroundColor,
        bottomNavigationBar: bottomWidget(context),
        appBar: AppBar(
          leadingWidth: 100,
          leading: Row(
            children: [
              IconButton(
                onPressed: () async {
                  late SharedPreferences prefs;
                  prefs = await SharedPreferences.getInstance();
                  if (prefs.getString('isImageUpload') == "true") {
                    await prefs.setString('isImageUpload', 'false');
                    pop(context);
                    pop(context);
                  } else {
                    await prefs.setString('isImageUpload', 'false');
                    Navigator.pop(context);
                  }
                },
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
          title: Text(
            'Visitor Details',
            style: TextStyle(
              color: foregroundColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: backgroundColor,
        ),
        body: WillPopScope(
          onWillPop: () async {
            late SharedPreferences prefs;
            prefs = await SharedPreferences.getInstance();
            if (prefs.getString('isImageUpload') == "true") {
              await prefs.setString('isImageUpload', 'false');
              pop(context);
              pop(context);
              return false;
            } else {
              await prefs.setString('isImageUpload', 'false');
              Navigator.pop(context);
              return false;
            }
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                children: [
                  data.isEntryExpired! && data.is1stDayPass
                      ? Container(
                          decoration: BoxDecoration(
                              color: Color.fromARGB(
                                  255, 207, 14, 7), // Background color
                              borderRadius:
                                  BorderRadius.circular(30), // Rounded corners
                              border: Border.all(
                                color: red, // Border color
                                width: 3, // Border width
                              )),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/alertt_triangle.png",
                                  height: 30,
                                  width: 30,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'First day ticket expired',
                                  style: TextStyle(
                                    color: white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SizedBox(
                          height: 1,
                        ),
                  (data.isEntryExpired == true)
                      ? Container(
                          decoration: BoxDecoration(
                              color: Color.fromARGB(
                                  255, 207, 14, 7), // Background color
                              borderRadius:
                                  BorderRadius.circular(30), // Rounded corners
                              border: Border.all(
                                color: red, // Border color
                                width: 3, // Border width
                              )),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/alertt_triangle.png",
                                  height: 30,
                                  width: 30,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Ticket expired',
                                  style: TextStyle(
                                    color: white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SizedBox(
                          height: 1,
                        ),
                  scanningType == ScanningType.badge &&
                          (data.isSingleEntry ||
                              data.isOnsiteSingleEntry ||
                              data.stdInviteByExibitor ||
                              data.is1stDayPass) &&
                          (timeentry != null)
                      ? Container(
                          decoration: BoxDecoration(
                              color: white,
                              borderRadius: defaultCircularBorderRadius),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              'Badge Already Used',
                              style: TextStyle(
                                color: red,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        )
                      : SizedBox(
                          height: 1,
                        ),
                  (kIsWeb &&
                          (data.isMultiEntry ||
                              data.isExhibitor ||
                              data.isBizPass ||
                              data.isOnsiteMultiEntry ||
                              data.isOnsiteBizPass))
                      ? FilledButton(
                          onPressed: () => _onPrint(),
                          child: const Text('Print Badge Info'),
                        )
                      : SizedBox(
                          height: 1,
                        ),
                  SizedBox(
                    height: 20,
                  ),
                  if (scanningType == ScanningType.ticket)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          fixedSize: const Size(double.maxFinite, 50),
                          side: (data.isEntryExpired! && data.is1stDayPass)
                              ? BorderSide.none
                              : BorderSide(color: foregroundColor)),
                      onPressed: null,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          data.badge == null
                              ? data.is_child! || data.isOnsiteChildEntry
                                  ? 'Issue Child Badge'
                                  : data.isMultiEntry || data.isOnsiteMultiEntry
                                      ? 'Issue All day Badge'
                                      : data.isBizPass || data.isOnsiteBizPass
                                          ? 'Issue Business Badge'
                                          : data.is1stDayPass &&
                                                  !data.isEntryExpired!
                                              ? 'Issue First day Badge'
                                              : data.isSingleEntry ||
                                                      data.isOnsiteSingleEntry
                                                  ? 'Issue Single entry Badge'
                                                  : data.stdInviteByExibitor
                                                      ? 'Issue Invite Badge'
                                                      : data.isExhibitor
                                                          ? 'Issue Exhibitor badge'
                                                          : ''
      
                              //-----------------------------------------------------------------------
                              : data.is_child! || data.isOnsiteChildEntry
                                  ? 'Reissue Child Badge'
                                  : data.isMultiEntry || data.isOnsiteMultiEntry
                                      ? 'Reissue All day Badge'
                                      : data.isBizPass || data.isOnsiteBizPass
                                          ? 'Reissue Business Badge'
                                          : data.is1stDayPass &&
                                                  !data.isEntryExpired!
                                              ? 'First day Badge'
                                              : data.isSingleEntry ||
                                                      data.isOnsiteSingleEntry
                                                  ? 'Single entry'
                                                  : data.stdInviteByExibitor
                                                      ? 'Invite Entry'
                                                      : data.isExhibitor
                                                          ? 'Reissue Exhibitor badge'
                                                          : '',
                          style: TextStyle(
                            color: foregroundColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  const Gap(defaultPadding),
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        constraints:
                            const BoxConstraints(maxWidth: 300, maxHeight: 300),
                        width: deviceWidth / 3,
                        height: deviceWidth / 3,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: selectedImage != null
                              ? DecorationImage(
                                  image: NetworkImage(selectedImage!))
                              : null,
                          border: Border.all(
                            width: 1,
                            color: foregroundColor,
                          ),
                        ),
                        child: selectedImage == null
                            ? FittedBox(
                                child: Icon(
                                Icons.person,
                                color: foregroundColor,
                              ))
                            : null,
                      ),
                      if (widget.scanningType == ScanningType.ticket && !kIsWeb)
                        Transform.translate(
                          offset: const Offset(8, 8),
                          child: BlocConsumer<ImageBloc, ImageState>(
                              listener: (context, state) async {
                            if (state is ImageUploadSuccess) {
                              setNetworkImage(state.imageUrl);
                              late SharedPreferences prefs;
                              prefs = await SharedPreferences.getInstance();
                              prefs.setString('isImageUpload', 'true');
                            } else if (state is ImageUploadFailure) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text("Upload Failed: ${state.error}")),
                              );
                            }
                          }, builder: (context, state) {
                            if (state is ImageUploading) {
                              return const CircularProgressIndicator();
                            }
      
                            return IconButton(
                              icon: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                    color: white, shape: BoxShape.circle),
                                child: const Icon(
                                  Icons.add_a_photo_rounded,
                                  color: darkGreen,
                                  size: 20,
                                ),
                              ),
                              color: white,
                              onPressed: imageIconPress,
                            );
                          }),
                        )
                    ],
                  ),
                  const Gap(defaultPadding),
                  Text(
                    data.dataEntryDone ? data.name : 'Data Entry not done',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: foregroundColor,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (data.isExhibitor)
                    const Chip(
                      label: Text(
                        'Exhibitor',
                        style: TextStyle(color: black),
                      ),
                      backgroundColor: Colors.yellow,
                    ),
                  if (data.dataEntryDone)
                    Text(
                      [
                        if (data.district != null && data.district.isNotEmpty)
                          data.district,
                        if (data.state != null && data.state.isNotEmpty)
                          data.state,
                        'India'
                      ].where((part) => part.isNotEmpty).join(', '),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foregroundColor,
                      ),
                    ),
                  const Gap(defaultPadding / 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Theme(
                        data: ThemeData(
                          textSelectionTheme: const TextSelectionThemeData(
                            selectionColor: yellow,
                            selectionHandleColor: yellow,
                            cursorColor: yellow,
                          ),
                        ),
                        child: SelectableText(
                          data.mobile,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: foregroundColor,
                          ),
                        ),
                      ),
                      const Gap(defaultPadding / 4),
                      (data.isSingleEntry ||
                              data.isMultiEntry ||
                              data.isOnsiteSingleEntry ||
                              data.isOnsiteMultiEntry ||
                              data.isChildEntry ||
                              data.isOnsiteChildEntry ||
                              data.isBizPass ||
                              data.isOnsiteBizPass)
                          ? Tooltip(
                              message: data.isOnsite ? 'Onsite' : 'Online',
                              triggerMode: TooltipTriggerMode.tap,
                              child: CircleAvatar(
                                backgroundColor: data.isOnsite ? yellow : green,
                                radius: 10,
                              ),
                            )
                          : SizedBox(
                              height: 1,
                            )
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(defaultPadding / 2),
                    child: Divider(
                      color: foregroundColor,
                      indent: deviceWidth / 4,
                      endIndent: deviceWidth / 4,
                    ),
                  ),
                  if (data.email != null)
                    Text(
                      data.email!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foregroundColor,
                      ),
                    ),
                  const Gap(defaultPadding / 2),
                  if (data.organization != null)
                    Text(
                      data.organization!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foregroundColor,
                      ),
                    ),
                  const Gap(defaultPadding),
                  WhiteRow(
                    color: foregroundColor,
                    values: [
                      TableKeyVal(
                        tkey: 'Ticket Code',
                        tvalue: data.ticketCode.toString(),
                      ),
                      if (data.ticketIssueDate != null)
                        TableKeyVal(
                          tkey: 'Ticket Created On',
                          tvalue: DateFormat('d/M/y')
                              .add_jm()
                              .format(data.ticketIssueDate!),
                        ),
                      // if (scanningType == ScanningType.ticket)
                      if (data.badge != null)
                        TableKeyVal(
                          tkey: 'Badge Code',
                          tvalue: data.badge!,
                        ),
                      // if (scanningType == ScanningType.badge)
      
                      if (data.badgeIssueDate != null)
                        TableKeyVal(
                          tkey: 'Badge Issued On',
                          tvalue: DateFormat('d/M/y')
                              .add_jm()
                              .format(data.badgeIssueDate!),
                        ),
                      if (data.volunteerId != null)
                        TableKeyVal(
                          tkey: 'Volunteer ID',
                          tvalue: data.volunteerId.toString(),
                        )
                    ],
                  ),
                  const Gap(defaultPadding),
                  if (data.attended != null)
                    EntryLogWidget(
                      visitLog: data.attended!,
                      color: foregroundColor,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onPrint() async {
    try {
      // Prefer the same image you show in the circle avatar
      final String? imageUrl = selectedImage ?? data.image;

      // 1. Get image bytes (from network OR fallback asset)
      Uint8List imageBytes;

      if (imageUrl != null && imageUrl.isNotEmpty) {
        // Network image from data.image / selectedImage
        final res = await http.get(Uri.parse(imageUrl));
        if (res.statusCode == 200) {
          imageBytes = res.bodyBytes;
        } else {
          // fallback to local asset if download fails
          final bd =
              await rootBundle.load('assets/images/empty_profile_pic.png');
          imageBytes = bd.buffer.asUint8List();
        }
      } else {
        // No image → use default placeholder asset
        final bd = await rootBundle.load('assets/images/empty_profile_pic.png');
        imageBytes = bd.buffer.asUint8List();
      }

      // 2. Build the small badge-info PDF
      if (data.isExhibitor) {
        final pdfBytes = await buildBadgeInfoAreaPdf(
          fullName: data.name,
          designation: data.designation ?? '',
          companyName:
              data.invitedByOrganisationName ?? '', // exhibitor company name
          profileImageBytes: imageBytes,
        );
        // 3. Open the print dialog
        await Printing.layoutPdf(
          onLayout: (_) async => pdfBytes,
        );
      } else {
        final pdfBytes = await buildBadgeInfoAreaPdf(
          fullName: data.name,
          profileImageBytes: imageBytes,
        );
        // 3. Open the print dialog
        await Printing.layoutPdf(
          onLayout: (_) async => pdfBytes,
        );
      }
    } catch (e, st) {
      debugPrint('Print error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to print badge: $e')),
        );
      }
    }
  }

  Widget bottomWidget(BuildContext context) {
    if (scanningType == ScanningType.badge) {
      if ((data.isSingleEntry ||
              data.isOnsiteSingleEntry ||
              data.stdInviteByExibitor ||
              data.is1stDayPass ||
              data.isChildEntry ||
              data.isOnsiteChildEntry) &&
          timeentry != null) {
        return SizedBox(height: 1);
      } else {
        return Container(
          color: white,
          child: InkWell(
            onTap: () async {
              if (data.isEntryExpired == true) {
                pop(context);
              } else {
                if (kIsWeb) {
                  // await ref.read(scanProvider).markAttended();
                  context
                      .read<MarkAttendedBloc>()
                      .add(MarkAttended(badgeCode: data.badge!));
                  showSnack(context, "Thank you visiting Kisan");
                  pop(context);
                } else {
                  context
                      .read<MarkAttendedBloc>()
                      .add(MarkAttended(badgeCode: data.badge!));

                  var markAttendedState = await context
                      .read<MarkAttendedBloc>()
                      .stream
                      .firstWhere((state) =>
                          state.status == MarkAttendedStatus.success ||
                          state.status == MarkAttendedStatus.error);

                  if (markAttendedState.status == MarkAttendedStatus.success) {
                    await await push(
                        context,
                        IssueResultScreen(
                            issueType: markAttendedState.issueType!));
                  }
                }
              }
            },
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                  color: white, borderRadius: defaultCircularBorderRadius),
              alignment: Alignment.center,
              child: Text(
                (data.isEntryExpired == true) ? "Back to Scanner" : 'NEXT',
                style: TextStyle(
                  color: black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
        );
      }
    } else {
      return Container(
        // color: backgroundColor,
        padding: const EdgeInsets.all(defaultPadding),
        child: InkWell(
          onTap: () async {
            if (data.badge == null) {
              if (data.isEntryExpired! && data.is1stDayPass) {
                pop(context);
              } else if (data.badge == null && (data.isEntryExpired!)) {
                pop(context);
              } else {
                await push(
                    context,
                    ScanScreen(
                      isOnlineChildTicket: data.is_child!,
                      scanType: ScanType.issueOnlineBadge,
                      ticketCode: data.ticketCode.toString(),
                      ticketData: data,
                      isComingFromSupport: true,
                      image: uploadedImage,
                    ));
              }
            } else {
              // CASE 1: Entry expired → close screen
              if (data.isEntryExpired == true) {
                pop(context);
                return;
              }

              // CASE 2: Passes where we should NOT go to reissue screen
              final shouldNotReissue = (data.stdInviteByExibitor == true) ||
                  (data.is1stDayPass == true) ||
                  (data.isOnsiteSingleEntry == true) ||
                  data.isChildEntry ||
                  data.isOnsiteChildEntry ||
                  (data.isSingleEntry == true);

              if (shouldNotReissue) {
                // Do nothing & stay on this screen
                return;
              }

              // CASE 3: Valid multi-entry → go to reissue scan screen
              await push(
                context,
                ScanScreen(
                  isOnlineChildTicket: data.is_child!,
                  scanType: ScanType.reissue,
                  ticketCode: data.ticketCode.toString(),
                  ticketData: data,
                  image: uploadedImage,
                ),
              );
            }
          },
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              borderRadius: defaultCircularBorderRadius,
              color:
                  data.isMultiEntry && data.is_child! ? white : foregroundColor,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                (data.isEntryExpired! && (data.is1stDayPass))
                    ? Icon(
                        Icons.arrow_back,
                        color: white,
                      )
                    : SizedBox(height: 1),
                SizedBox(width: 10),
                Text(
                  data.badge == null && data.isEntryExpired!
                      ? "Back to Scanner"
                      : (data.isEntryExpired! && (data.is1stDayPass))
                          ? "Back to Scanner"
                          : (data.isEntryExpired!)
                              ? "Back to Scanner"
                              : (data.badge != null &&
                                      (data.isSingleEntry ||
                                          data.isOnsiteSingleEntry ||
                                          data.stdInviteByExibitor ||
                                          data.isChildEntry ||
                                          data.isOnsiteChildEntry ||
                                          data.is1stDayPass))
                                  ? "Ticket Already Used"
                                  : data.badge == null
                                      ? 'SCAN BADGE QR'
                                      : "The Scan Badge QR To Reissue",
                  style: TextStyle(
                      color: data.isMultiEntry && data.is_child!
                          ? black
                          : backgroundColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}

class EntryLogWidget extends StatelessWidget {
  const EntryLogWidget({
    Key? key,
    required this.visitLog,
    required this.color,
  }) : super(key: key);

  final List<VisitLog> visitLog;

  final Color color;

  Color get foregroundColor {
    return white;
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;
    var count = visitLog.length;

    // visitLog.removeLast();
    return count != 0
        ? Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Align(
                    alignment: Alignment.topLeft,
                    child: Text('Entry Log($count)',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: foregroundColor))),
              ),
              const Divider(
                color: Colors.white,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        right: 1,
                        left: deviceWidth * 0.25,
                        top: 10,
                        bottom: 10),
                    child: Text('Entry time',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: foregroundColor)),
                  ),
                  Padding(
                    padding: EdgeInsets.all(1),
                    child: Text('Exit Time',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: foregroundColor)),
                  ),
                ],
              ),
              Container(
                child: ListView.builder(
                    itemCount: visitLog.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.vertical,
                    itemBuilder: (context, index) {
                      var mIndex = index + 1;
                      String mExitTime;
                      if (visitLog[index].exitTime != null) {
                        var dateFormat = DateFormat("yyyy-MM-dd hh:mm aa");
                        var utcDate = dateFormat.format(DateTime.parse(
                            visitLog[index]
                                .exitTime
                                .toString())); // pass the UTC time here
                        var localDate = dateFormat
                            .parse(utcDate, false)
                            .toLocal()
                            .toString();
                        var newExitDateTime = DateFormat("hh:mm a")
                            .format(DateTime.parse(localDate));
                        mExitTime = newExitDateTime;
                      } else {
                        mExitTime = "NO SCAN";
                      }

                      var dateFormat = DateFormat("yyyy-MM-dd hh:mm aa");
                      var utcDate = dateFormat.format(DateTime.parse(
                          visitLog[index]
                              .entryTime
                              .toString())); // pass the UTC time here
                      var localDate =
                          dateFormat.parse(utcDate, false).toLocal().toString();
                      var newEntryDate = DateFormat("dd MMM   -   hh:mm a")
                          .format(DateTime.parse(localDate));
                      return Container(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(mIndex.toString(),
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      color: foregroundColor)),
                              Text(newEntryDate,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      color: foregroundColor)),
                              Text(mExitTime,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      color: visitLog[index].exitTime == null
                                          ? Colors.red.shade700
                                          : foregroundColor)),
                            ],
                          ),
                        ),
                      );
                    }),
              ),
            ],
          )
        : const SizedBox(
            height: 1,
          );
  }
}

class WhiteRow extends StatelessWidget {
  const WhiteRow({
    super.key,
    required this.values,
    required this.color,
  });

  final List<TableKeyVal> values;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: color),
      children: values
          .map((e) => TableRow(children: [
                TableCell(
                  verticalAlignment: TableCellVerticalAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Text(
                      e.tkey,
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                TableCell(
                  verticalAlignment: TableCellVerticalAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Theme(
                      data: ThemeData(
                        textSelectionTheme: const TextSelectionThemeData(
                          selectionColor: yellow,
                          selectionHandleColor: yellow,
                          cursorColor: yellow,
                        ),
                      ),
                      child: SelectableText(
                        e.tvalue,
                        style: TextStyle(color: color),
                      ),
                    ),
                  ),
                ),
              ]))
          .toList(),
    );
  }
}

class TableKeyVal {
  final String tkey;
  final String tvalue;

  TableKeyVal({
    required this.tkey,
    required this.tvalue,
  });
}
