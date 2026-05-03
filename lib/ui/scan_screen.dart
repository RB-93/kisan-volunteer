import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:sn_progress_dialog/sn_progress_dialog.dart';
import 'package:welcome_flutter/bloc/upgrade_ticket/upgrade_ticket_bloc.dart';
import 'package:welcome_flutter/ui/upgrade_ticket_details.dart';

import '../bloc/disconnect/disconnect_bloc.dart';
import '../bloc/exit_scan/exit_scan_bloc.dart';
import '../bloc/issue_online_badge/issue_online_badge_bloc.dart';
import '../bloc/issue_onsite_badge/issue_onsite_badge_bloc.dart';
import '../bloc/onsite_data_entry/data_entry_bloc.dart';
import '../bloc/onsite_data_entry/data_entry_event.dart';
import '../bloc/scan_badge/scan_badge_bloc.dart';
import '../bloc/scan_ticket/scan_ticket_bloc.dart';
import '../constant/constant.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/overlay.dart';
import '../constant/helper/pop_up.dart';
import '../constant/helper/scanner_error_widget.dart';
import '../model/data_entry_obj.dart';
import '../model/ticket_data.dart';
import 'badge_scan_error.dart';
import 'issue_result_screen.dart';
import 'print_badge_detail.dart';
import 'ticket_details.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class ScanScreen extends StatefulWidget {
  ScanScreen(
      {super.key,
      required this.scanType,
      this.ticketCode,
      this.image,
      this.isChild,
      this.isOnlineChildTicket,
      this.onsiteType,
      this.ticketTypeOnsite,
      this.upgradeTicketType,
      this.badgeCode,
      this.isComingFromSupport,
      this.ticketData});

  final ScanType? scanType;

  final String? ticketCode;
  final String? badgeCode;
  final bool? isOnlineChildTicket;

  final String? ticketTypeOnsite;

  final String? image;
  final int? isChild;
  final TicketData? ticketData;

  final OnsiteType? onsiteType;
  final String? upgradeTicketType;
  bool? isComingFromSupport;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  String codeStr = '';
  MobileScannerController controller = MobileScannerController(
    autoStart: false,
    torchEnabled: false,
  );
  bool permissionGiven = false;

  bool manualEnter = false;

  TextEditingController manualController = TextEditingController();

  bool isVIP = false;

  late ProgressDialog pd;
  final formKey = GlobalKey<FormState>();

  final node = FocusScopeNode();

  var registerTypeCode;

  late DataEntryObj updatedObj;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.barcodes.listen(_onQRViewCreated);
    _initialize();
    pd = ProgressDialog(context: context);
  }

  Future<void> _initialize() async {
    if (!kIsWeb) {
      await checkPermission();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    switch (state) {
      case AppLifecycleState.resumed:
        // App visible again → start camera if permission is ok
        if (permissionGiven) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            controller.start();
          });
        }
        break;

      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        // App not fully visible → stop camera
        controller.stop();
        break;

      case AppLifecycleState.detached:
        // App is being destroyed – nothing special, dispose() will handle
        break;
    }
  }

  @override
  void reassemble() async {
    super.reassemble();
    if (Platform.isAndroid) {
      controller.stop();
    } else if (Platform.isIOS) {
      await controller.start();
    }
  }

  Future<void> _showMyDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.camera_alt,
                size: 50,
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                'Please allow access to Phone Camera',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'To scan visitor badges and capture their information you need to allow connect app to access your phone camera',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  'Tap on Allow Access > Permissions > Turn Camera on',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Deny',
                style: TextStyle(color: Colors.black54),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(
              width: 20,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                      colors: [Color(0xff28A938), Color(0xff009B48)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight)),
              child: TextButton(
                child: const Text(
                  'Allow Access',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> checkPermission() async {
    try {
      final status = await Permission.camera.status;

      if ((status.isDenied && permissionCount >= 1) ||
          status.isPermanentlyDenied) {
        await _showMyDialog();
      } else {
        if (status != PermissionStatus.granted) {
          final request = await Permission.camera.request();

          if (request == PermissionStatus.granted) {
            setState(() {
              permissionGiven = true;
            });
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await controller.start(); // ✅ Safe to call now
            });
          }
          if (request == PermissionStatus.denied) {
            setState(() {
              permissionCount++;
            });
          }
        } else {
          setState(() {
            permissionGiven = true;
          });
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await controller.start(); // ✅ Safe to call now
          });
        }
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> resumeCamera() async {
    if (!kIsWeb) {
      Future.delayed(Duration(seconds: 1), () async {
        await controller.start();
      });
    }
  }

  String get title {
    switch (widget.scanType) {
      case ScanType.scanticket:
        return 'Scan Ticket';
      case ScanType.issueOnlineBadge:
        return 'SCAN BADGE QR';
      case ScanType.issueOnsiteBadge:
        return 'Issue Onsite Badge';
      case ScanType.verifybadge:
        return 'Scan Badge';
      case ScanType.exitScan:
        return 'Exit Scan';
      case ScanType.disconnect:
        return 'Scan Badge QR code';
      case ScanType.scanBadge:
        return 'Scan Badge';
      case ScanType.upgradeTicketDetail:
        return 'Scan Badge';
      case ScanType.upgradeTicket:
        return 'Scan Badge QR';
      case ScanType.printBadge:
        return 'Scan Badge QR';
      case ScanType.reissue:
        return 'SCAN BADGE QR';
      case ScanType.kisanTeam:
        return 'SCAN BADGE QR';
      case null:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  Color get backgroundColor {
    switch (widget.scanType) {
      case ScanType.scanticket:
        return darkGreen;
      case ScanType.issueOnlineBadge:
        return darkGreen;
      case ScanType.issueOnsiteBadge:
        return darkGreen;
      case ScanType.verifybadge:
        return darkGreen;
      case ScanType.exitScan:
        return redBrown;
      case ScanType.disconnect:
        return bluedisconnect;
      case ScanType.scanBadge:
        return darkGreen;
      case ScanType.upgradeTicketDetail:
        return darkGreen;
      case ScanType.upgradeTicket:
        return darkGreen;
      case ScanType.printBadge:
        return brown;
      case ScanType.kisanTeam:
        return darkGreen;
      case null:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ScanType.reissue:
        return darkGreen;
    }
  }

  String get enterManualText {
    switch (widget.scanType) {
      case ScanType.scanticket:
        return 'Enter ticket code here..';
      case ScanType.issueOnlineBadge:
        return 'Enter badge code here...';
      case ScanType.issueOnsiteBadge:
        return 'Enter badge code here...';
      case ScanType.verifybadge:
        return 'Enter badge code here...';
      case ScanType.exitScan:
        return 'Enter badge code here...';
      case ScanType.disconnect:
        return 'Enter badge code here...';
      case ScanType.scanBadge:
        return 'Enter badge code here...';
      case ScanType.upgradeTicketDetail:
        return 'Enter badge code here...';
      case ScanType.upgradeTicket:
        return 'Enter badge code here...';
      case ScanType.printBadge:
        return 'Enter badge code here...';
      case ScanType.reissue:
        return 'Enter badge code here...';
      case ScanType.kisanTeam:
        return 'Enter badge code here...';
      case null:
        throw UnimplementedError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
              onPressed: () {
                pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: white,
              )),
          backgroundColor: backgroundColor,
          title: Text(
            title,
            style: const TextStyle(color: white),
          ),
          actions: [
            IconButton(
              onPressed: () async {
                setState(() {
                  manualEnter = !manualEnter;
                });

                manualEnter
                    ? await controller.stop()
                    : await controller.start();
              },
              icon: Icon(
                manualEnter ? Icons.qr_code_scanner : Icons.keyboard,
                color: white,
              ),
            )
          ],
        ),
        body: manualEnter
            ? manualEnterBody()
            : kIsWeb
                ? scanQRWebBody()
                : scanQRBody(),
      ),
    );
    //);
  }

  scanQRWebBody() {
    return FocusScope(
      autofocus: true,
      node: node,
      onKeyEvent: (_, e) {
        if (e.logicalKey == LogicalKeyboardKey.enter) {
          if (codeStr.isNotEmpty) {
            codeReceived(codeStr);
            codeStr = '';
            node.requestFocus();
            return KeyEventResult.handled;
          } else {
            return KeyEventResult.ignored;
          }
        }
        if (e.character != null && e.character != ' ') {
          final String character = e.character!;

          codeStr = codeStr + character;

          return KeyEventResult.handled;
        } else {
          return KeyEventResult.ignored;
        }
      },
      child: Container(
        color: backgroundColor,
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scan Code',
              style: TextStyle(
                color: white,
                fontSize: 50,
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(
              Icons.qr_code_rounded,
              color: white,
              size: 300,
            )
          ],
        ),
      ),
    );
  }

  Widget scanQRBody() {
    var mediaQuery = MediaQuery.of(context).size;
    var heightFactor = Platform.isIOS ? 0.4 : 0.35;

    /// Scanner scan window metrics
    final scanWindoww = Rect.fromCenter(
      center: Offset(
        mediaQuery.width / 2,
        mediaQuery.height / 2,
      ),
      width: mediaQuery.width * 0.7,
      height: mediaQuery.width * 0.7,
    );
    if (permissionGiven) {
      return Stack(children: [
        MobileScanner(
          controller: controller,
          errorBuilder: (context, error) {
            return ScannerErrorWidget(error: error);
          },
          fit: BoxFit.cover,
        ),
        CustomPaint(
          size: mediaQuery,
          painter: ScannerOverlay1(
              scanWindow: scanWindoww,
              width: mediaQuery.width,
              height: mediaQuery.height),
        ),
        Positioned(
          top: 10,
          left: 10,
          right: 10,
          // alignment: Alignment.topCenter,
          child: Container(
            //alignment: Alignment.topRight,
            // height: 50,
            color: Colors.black.withOpacity(0.4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ToggleFlashlightButton(controller: controller),
                // StartStopMobileScannerButton(
                // controller: controller),
                SwitchCameraButton(controller: controller),
                // AnalyzeImageFromGalleryButton(controller: controller),
              ],
            ),
          ),
        ),
      ]);
    } else {
      return const Center(
          child: Text(
        'Permission not Granted',
        style: TextStyle(
          color: green,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ));
    }
  }

  Widget manualEnterBody() {
    return Padding(
      padding: const EdgeInsets.all(defaultPadding),
      child: Center(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                autofocus: true,
                controller: manualController,
                textAlign: TextAlign.center,
                // keyboardType: TextInputType.number,
                textInputAction: TextInputAction.go,
                onFieldSubmitted: (_) {
                  textSubmit();
                },
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Code should not be empty';
                  }
                  return null;
                },
                inputFormatters: [
                  // FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                  FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]'))
                ],
                decoration: InputDecoration(
                  labelText: enterManualText,
                ),
              ),
              const Gap(defaultPadding),
              InkWell(
                  onTap: () async {
                    textSubmit();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'NEXT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: white,
                      ),
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }

  textSubmit() async {
    FocusScope.of(context).unfocus();
    if (formKey.currentState!.validate()) {
      final String filtered = manualController.text.trim();

      pd.show(max: 100, msg: 'Loading');

      try {
        await codeReceived(filtered);
      } finally {
        manualController.clear();
        setState(() {
          manualEnter = false;
        });
        pd.close();
      }
    }
  }

  _onQRViewCreated(BarcodeCapture barcodes) async {
    await controller.stop();
    if (!manualEnter) {
      setState(() {
        this.controller = controller;
      });

      String resultStr = '';
      //int codeInt = 0;

      if (mounted) {
        setState(() {
          for (var code in barcodes!.barcodes) {
            resultStr = code.rawValue ?? '';
            print('code: $resultStr');
            //codeInt = int.parse(resultStr);

            if (resultStr != null || resultStr != "") {
              process(resultStr!);
            }
          }
        });
      }
    }
  }

  Future<void> process(String code) async {
    await codeReceived(code);
  }

  Future<void> codeReceived(String code) async {
    dynamic issueTypeCode;
    switch (widget.scanType) {
      case ScanType.scanticket:
        {
          context.read<ScanTicketBloc>().add(ScanTicket(ticketCode: code));

          var scanTicketState = await context
              .read<ScanTicketBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ScanTicketStatus.success ||
                  state.status == ScanTicketStatus.error);

          if (scanTicketState.status == ScanTicketStatus.success) {
            if (scanTicketState.badgeScanAction !=
                BadgeScanAction.ticketFound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: scanTicketState.badgeScanAction!));
            } else {
              await push(
                  context,
                  TicketDetailsScreen(
                    data: scanTicketState.ticket!,
                    scanningType: ScanningType.ticket,
                    isVIP: isVIP,
                  ));
            }
            await resumeCamera();
          }
        }
        break;
      case ScanType.issueOnlineBadge:
        {
          var scannedTicket;
          if (widget.isComingFromSupport == true) {
            scannedTicket = widget.ticketData;
            widget.isComingFromSupport = false;
          } else {
            scannedTicket = context.read<ScanTicketBloc>().state.ticket;
          }
          print(scannedTicket);
          if (scannedTicket!.isMultiEntry && widget.isOnlineChildTicket!) {
            issueTypeCode = "multi_entry";
            if (!isValidVisitorBadge(code, "multi_entry_child")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isMultiEntry) {
            issueTypeCode = "multi_entry";
            if (!isValidVisitorBadge(code, "multi_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isSingleEntry) {
            issueTypeCode = "single_entry";

            if (!isValidVisitorBadge(code, "single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          }
          if (scannedTicket.isBizPass) {
            issueTypeCode = "biz_pass";

            if (!isValidVisitorBadge(code, "biz_pass")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isChildEntry) {
            issueTypeCode = "child_single_entry";

            if (!isValidVisitorBadge(code, "child_single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.is1stDayPass) {
            issueTypeCode = "first_day_single_entry";

            if (!isValidVisitorBadge(code, "first_day_single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isExhibitor) {
            issueTypeCode = "exibitor";

            if (!isValidVisitorBadge(code, "exhibitor")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.stdInviteByExibitor) {
            issueTypeCode = "invite";

            if (!isValidVisitorBadge(code, "std_invite_by_exh")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isBizPass || scannedTicket.isOnsiteBizPass) {
            issueTypeCode = "biz_pass";

            if (!isValidVisitorBadge(code, "biz_pass")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else {
            if (!isValidVisitorBadge(code, "")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          }

          context.read<IssueOnlineBadgeBloc>().add(IssueOnlineBadge(
              ticketCode: widget.ticketCode!,
              badgeCode: code,
              imageUrl: widget.image));

          var issueOnlineState = await context
              .read<IssueOnlineBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == IssueOnlineBadgeStatus.success ||
                  state.status == IssueOnlineBadgeStatus.error);

          if (issueOnlineState.status == IssueOnlineBadgeStatus.success) {
            if (manualEnter) {
              Navigator.pop(context);
              await push(
                  context,
                  IssueResultScreen(
                    issueType: issueOnlineState.issueType!,
                    issuedColorType: issueTypeCode,
                  ));
            } else {
              await push(
                  context,
                  IssueResultScreen(
                    issueType: issueOnlineState.issueType!,
                    issuedColorType: issueTypeCode,
                  ));
            }
            await resumeCamera();
          }
        }
        break;

      case ScanType.issueOnsiteBadge:
        if (code.isNotEmpty && RegExp(r'^[A-Za-z]').hasMatch(code)) {
          await push(
              context,
              const BadgeScanError(
                  badgeScanAction: BadgeScanAction.invalidBadge));

          await resumeCamera();
          return;
        } else {
          var codeParse = int.parse(code);
          registerTypeCode;

          if ((codeParse >= 2000001 && codeParse <= 2200001) ||
              (codeParse >= 17001 && codeParse <= 25001) ||
              (codeParse >= 1001 && codeParse <= 7001) ||
              (codeParse >= 110001 && codeParse <= 120001)) {
            final dataEntryBloc = context.read<DataEntryBloc>();
            final newOj = dataEntryBloc.dataEntryObj;

            if (newOj != null) {
              updatedObj = newOj.copyWith(badge: code);

              dataEntryBloc.add(SetDataEntryObjEvent(updatedObj));
            }

            if (widget.ticketTypeOnsite == "single_entry") {
              if ((codeParse >= 2000001 && codeParse <= 2200001)) {
                registerTypeCode = "onsite_single_entry";
              } else {
                showSnack(context,
                    "The scanned badge does not match your selected Ticket Type. Please try again.");
                await resumeCamera();
              }
            } else if (widget.ticketTypeOnsite == "multi_entry") {
              if (codeParse >= 17001 && codeParse <= 25001) {
                registerTypeCode = "onsite_multi_entry";
              } else {
                showSnack(context,
                    "The scanned badge does not match your selected Ticket Type. Please try again.");
                await resumeCamera();
              }
            } else if (widget.ticketTypeOnsite == "child_single_entry") {
              if (widget.isChild == 1) {
                if (codeParse >= 1001 && codeParse <= 7001) {
                  registerTypeCode = "onsite_child_single_entry";
                } else {
                  showSnack(context,
                      "The scanned badge does not match your child badge series. Please try again.");
                  await resumeCamera();
                }
              } else {
                showSnack(context,
                    "The scanned badge does not match your selected Ticket Type. Please try again.");
                await resumeCamera();
              }
            } else if (widget.ticketTypeOnsite == "biz_pass") {
              if (codeParse >= 110001 && codeParse <= 120001) {
                registerTypeCode = "onsite_biz_pass";
              } else {
                showSnack(context,
                    "The scanned badge does not match your selected Ticket Type. Please try again.");
                await resumeCamera();
              }
            } else {
              showSnack(context,
                  "The scanned badge does not match your selected Ticket Type. Please try again.");
              await resumeCamera();
            }

            context.read<IssueOnsiteBadgeBloc>().add(
                  IssueOnsiteBadgeEvent(
                      widget.isChild, registerTypeCode, updatedObj),
                );
            pd.close();

            setState(() {
              manualEnter = false;
            });

            var scanBadgeState = await context
                .read<IssueOnsiteBadgeBloc>()
                .stream
                .firstWhere((state) =>
                    state.status == OnsiteBadgeStatus.success ||
                    state.status == OnsiteBadgeStatus.error);

            if (scanBadgeState.isSuccess == true) {
              final issueResponse = scanBadgeState.issueType;
           await   push(
                context,
                IssueResultScreen(
                  issuedColorType: registerTypeCode,
                  issueType: issueResponse,
                ),
              );
            } else if (scanBadgeState.isSuccess == false) {
              final issueResponse = scanBadgeState.issueType;
              await push(
                context,
                IssueResultScreen(
                  issuedColorType: registerTypeCode,
                  issueType: issueResponse,
                ),
              );
            }

            await resumeCamera();
          } else {
            await push(
                context,
                const BadgeScanError(
                    badgeScanAction: BadgeScanAction.invalidBadge));

            await resumeCamera();
            return;
          }
        }
        break;
      case ScanType.verifybadge:
        {
          context.read<ScanBadgeBloc>().add(
                ScanBadge(badgeCode: code, actionfor: ""),
              );

          var scanBadgeState = await context
              .read<ScanBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ScanBadgeStatus.success ||
                  state.status == ScanBadgeStatus.error);

          if (scanBadgeState.status == ScanBadgeStatus.success) {
            if (scanBadgeState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: BadgeScanAction.badgenotfound));
            } else {
              final badgedata = scanBadgeState.scannedBadge!;

              await push(
                context,
                TicketDetailsScreen(
                  data: badgedata,
                  scanningType: ScanningType.badge,
                  isVIP: isVIP,
                ),
              );
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.exitScan:
        {
          context.read<ExitScanBloc>().add(
                ExitScan(badgeCode: code),
              );

          var exitScanState = await context
              .read<ExitScanBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ExitScanStatus.success ||
                  state.status == ExitScanStatus.error);

          if (exitScanState.status == ExitScanStatus.success) {
            if (exitScanState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: exitScanState.badgeScanAction!));
            } else {
              showSnack(context, 'Thank You For Visiting Kisan');
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.disconnect:
        {
          context.read<DisconnectBloc>().add(
                Disconnect(badgeCode: code),
              );

          var disconnectState = await context
              .read<DisconnectBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == DisconnectStatus.success ||
                  state.status == DisconnectStatus.error);

          if (disconnectState.status == DisconnectStatus.success) {
            await push(
                context,
                IssueResultScreen(
                    issueType: disconnectState.issueType!,
                    issuedColorType: "disconnect"));
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;

      case ScanType.scanBadge:
        {
          context.read<ScanBadgeBloc>().add(
                ScanBadge(badgeCode: code, actionfor: ""),
              );

          var scanBadgeState = await context
              .read<ScanBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ScanBadgeStatus.success ||
                  state.status == ScanBadgeStatus.error);

          if (scanBadgeState.status == ScanBadgeStatus.success) {
            if (scanBadgeState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: BadgeScanAction.badgenotfound));
            } else {
              final badgedata = scanBadgeState.scannedBadge!;

              await push(
                context,
                TicketDetailsScreen(
                  isVIP: isVIP,
                  data: badgedata,
                  scanningType: ScanningType.badge,
                ),
              );
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.upgradeTicketDetail:
        {
          context.read<ScanBadgeBloc>().add(
                ScanBadge(badgeCode: code, actionfor: "welcome_upgrade"),
              );

          var scanBadgeState = await context
              .read<ScanBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ScanBadgeStatus.success ||
                  state.status == ScanBadgeStatus.error);

          if (scanBadgeState.status == ScanBadgeStatus.success) {
            if (scanBadgeState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: BadgeScanAction.badgenotfound));
            } else {
              final badgedata = scanBadgeState.scannedBadge!;

              await push(
                context,
                UpgradeTicketDetails(
                  data: badgedata,
                  scanningType: ScanningType.badge,
                ),
              );
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.upgradeTicket:
        {
          context.read<UpgradeTicketBloc>().add(
                UpgradeTicketEvent(
                    old_badge_code: widget.badgeCode!,
                    new_badge_code: code,
                    ticketTypeCode: widget.upgradeTicketType!),
              );

          var scanBadgeState = await context
              .read<UpgradeTicketBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == UpgradeTicketStatus.success ||
                  state.status == UpgradeTicketStatus.error);

          if (scanBadgeState.status == UpgradeTicketStatus.success) {
            if (scanBadgeState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: BadgeScanAction.badgenotfound));
            } else {
              final badgedata = scanBadgeState.ticket!.ticketTypeCode;
              final issueType = scanBadgeState.issueType;
              if (manualEnter) {
                Navigator.pop(context);
                await push(
                  context,
                  IssueResultScreen(
                    issueType: issueType,
                    issuedColorType: badgedata,
                  ),
                );
              } else {
                await push(
                  context,
                  IssueResultScreen(
                    issueType: issueType,
                    issuedColorType: badgedata,
                  ),
                );
              }
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.printBadge:
        {
          context.read<ScanBadgeBloc>().add(
                ScanBadge(badgeCode: code, actionfor: "welcome_upgrade"),
              );

          var scanBadgeState = await context
              .read<ScanBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == ScanBadgeStatus.success ||
                  state.status == ScanBadgeStatus.error);

          if (scanBadgeState.status == ScanBadgeStatus.success) {
            if (scanBadgeState.badgeScanAction != BadgeScanAction.badgefound) {
              await push(
                  context,
                  BadgeScanError(
                      badgeScanAction: BadgeScanAction.badgenotfound));
            } else {
              print(scanBadgeState.scannedBadge?.ticketTypeCode);
              await push(
                context,
                VisitorDetailsScreen(
                  visitorName: scanBadgeState.scannedBadge?.name ?? '',
                  companyName: scanBadgeState.scannedBadge?.organization ?? '',
                  designation: scanBadgeState.scannedBadge?.organization ?? '',
                  // stallNo: scanBadgeState.scannedBadge?.stallNo ?? 'Unknown',
                  badgeCode: scanBadgeState.scannedBadge?.badgeCode ?? '',
                  profileImageUrl: scanBadgeState.scannedBadge?.image,
                  ticketTypeCode:
                      scanBadgeState.scannedBadge?.ticketTypeCode ?? '',
                ),
              );
            }
            setState(() {
              manualEnter = false;
            });
            await resumeCamera();
          }
        }
        break;
      case ScanType.reissue:
        {
          var scannedTicket = widget.ticketData;
          print(scannedTicket);
          if (scannedTicket!.isMultiEntry && widget.isOnlineChildTicket!) {
            issueTypeCode = "multi_entry";
            if (!isValidVisitorBadge(code, "multi_entry_child")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isMultiEntry) {
            issueTypeCode = "multi_entry";
            if (!isValidVisitorBadge(code, "multi_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isSingleEntry) {
            issueTypeCode = "single_entry";

            if (!isValidVisitorBadge(code, "single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          }
          if (scannedTicket.isBizPass) {
            issueTypeCode = "biz_pass";

            if (!isValidVisitorBadge(code, "biz_pass")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isChildEntry) {
            issueTypeCode = "child_single_entry";

            if (!isValidVisitorBadge(code, "child_single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.is1stDayPass) {
            issueTypeCode = "first_day_single_entry";

            if (!isValidVisitorBadge(code, "first_day_single_entry")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isExhibitor) {
            issueTypeCode = "exibitor";

            if (!isValidVisitorBadge(code, "exhibitor")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.stdInviteByExibitor) {
            issueTypeCode = "invite";

            if (!isValidVisitorBadge(code, "std_invite_by_exh")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else if (scannedTicket.isBizPass || scannedTicket.isOnsiteBizPass) {
            issueTypeCode = "biz_pass";

            if (!isValidVisitorBadge(code, "biz_pass")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          } else {
            if (!isValidVisitorBadge(code, "")) {
              await push(
                  context,
                  const BadgeScanError(
                      badgeScanAction: BadgeScanAction.invalidBadge));
              await resumeCamera();
              return;
            }
          }

          context.read<IssueOnlineBadgeBloc>().add(IssueOnlineBadge(
              ticketCode: widget.ticketCode!,
              badgeCode: code,
              imageUrl: widget.image));

          var issueOnlineState = await context
              .read<IssueOnlineBadgeBloc>()
              .stream
              .firstWhere((state) =>
                  state.status == IssueOnlineBadgeStatus.success ||
                  state.status == IssueOnlineBadgeStatus.error);

          if (issueOnlineState.status == IssueOnlineBadgeStatus.success) {
            if (manualEnter) {
              Navigator.pop(context);
              await push(
                  context,
                  IssueResultScreen(
                    issueType: issueOnlineState.issueType!,
                    issuedColorType: issueTypeCode,
                  ));
            } else {
              await push(
                  context,
                  IssueResultScreen(
                    issueType: issueOnlineState.issueType!,
                    issuedColorType: issueTypeCode,
                  ));
            }
            await resumeCamera();
          }
        }
        break;
      case ScanType.kisanTeam:
        if (widget.ticketTypeOnsite == "kisan_team") {
          issueTypeCode = "kisan_team";

          if (!isValidVisitorBadge(code, "kisan_team")) {
            await push(
                context,
                const BadgeScanError(
                    badgeScanAction: BadgeScanAction.invalidBadge));

            return;
          } else {
            final dataEntryBloc = context.read<DataEntryBloc>();
            final newOj = dataEntryBloc.dataEntryObj;

            if (newOj != null) {
              updatedObj = newOj.copyWith(badge: code);

              dataEntryBloc.add(SetDataEntryObjEvent(updatedObj));
            }
            context.read<IssueOnsiteBadgeBloc>().add(
                  IssueOnsiteBadgeEvent(
                      widget.isChild, issueTypeCode, updatedObj),
                );
            pd.close();
            setState(() {
              manualEnter = false;
            });

            var scanBadgeState = await context
                .read<IssueOnsiteBadgeBloc>()
                .stream
                .firstWhere((state) =>
                    state.status == OnsiteBadgeStatus.success ||
                    state.status == OnsiteBadgeStatus.error);

            if (scanBadgeState.isSuccess == true) {
              final issueResponse = scanBadgeState.issueType;
             await push(
                context,
                IssueResultScreen(
                  issuedColorType: registerTypeCode,
                  issueType: issueResponse,
                ),
              );
            } else if (scanBadgeState.isSuccess == false) {
              final issueResponse = scanBadgeState.issueType;
              await push(
                context,
                IssueResultScreen(
                  issuedColorType: registerTypeCode,
                  issueType: issueResponse,
                ),
              );
            }
          }
        }
        break;
      case null:
        throw UnimplementedError();
    }
  }

  @override
  void dispose() async {
    controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

bool isValidExhBadge(String code) {
  if (code.startsWith('E')) {
    return true;
  }

  return false;
}

bool isValidVisitorBadge(String code, String ticketType) {
  dynamic intCode;
  if (ticketType != "exhibitor" && ticketType != "kisan_team") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      intCode = int.parse(code);
    }
  } else {
    intCode = code;
  }

  if (ticketType == "exhibitor") {
    if (code.length == 6) {
      if (code.startsWith("E")) {
        var part = code.split("E");
        var part1 = part[1];

        var num = int.parse(part1);

        int startExbRange = 10001;
        int endExbRange = 20001;
        if (num >= startExbRange && num <= endExbRange) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType == "kisan_team") {
    if (code.length == 4) {
      if (code.startsWith("K")) {
        var part = code.split("K");
        var part1 = part[1];

        var num = int.parse(part1);

        int startExbRange = 101;
        int endExbRange = 401;
        if (num >= startExbRange && num <= endExbRange) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "multi_entry") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 17001;
      int rangeVisitorEnd = 25001;
      if (intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "child_single_entry") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 1000;
      int rangeVisitorEnd = 6001;
      if (intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "single_entry") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 2000001;
      int rangeVisitorEnd = 2200001;
      if ((intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd)) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "first_day_single_entry") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 2000001;
      int rangeVisitorEnd = 2200001;

      if ((intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd)) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "biz_pass") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 110001;
      int rangeVisitorEnd = 120001;

      if ((intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd)) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (ticketType != "" && ticketType == "std_invite_by_exh") {
    if (!RegExp(r'^[A-Za-z]').hasMatch(code)) {
      int rangeVisitorStart = 2000001;
      int rangeVisitorEnd = 2200001;

      if ((intCode >= rangeVisitorStart && intCode <= rangeVisitorEnd)) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  if (!RegExp(r'^[0-9]+$').hasMatch(code) && ticketType == "exhibitor") {
    return false;
  }

  return true;
}

bool isValidStudentBadge(String code) {
  if (code.length != 4) {
    return false;
  }

  if (!RegExp(r'^[0-9]+$').hasMatch(code)) {
    return false;
  }

  return true;
}

class SwitchCameraButton extends StatelessWidget {
  const SwitchCameraButton({required this.controller, super.key});

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, state, child) {
        if (!state.isInitialized || !state.isRunning) {
          return const SizedBox.shrink();
        }

        final int? availableCameras = state.availableCameras;

        if (availableCameras != null && availableCameras < 2) {
          return const SizedBox.shrink();
        }

        final Widget icon;

        switch (state.cameraDirection) {
          case CameraFacing.front:
            icon = const Icon(Icons.camera_front);
          case CameraFacing.back:
            icon = const Icon(Icons.camera_rear);
          case CameraFacing.external:
            // TODO: Handle this case.
            icon = const Icon(Icons.camera_front);
          case CameraFacing.unknown:
            icon = const Icon(Icons.camera_front);
        }

        return IconButton(
          color: Colors.white,
          iconSize: 32.0,
          icon: icon,
          onPressed: () async {
            await controller.switchCamera();
          },
        );
      },
    );
  }
}

class ToggleFlashlightButton extends StatelessWidget {
  const ToggleFlashlightButton({required this.controller, super.key});

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, state, child) {
        if (!state.isInitialized || !state.isRunning) {
          return const SizedBox.shrink();
        }

        switch (state.torchState) {
          case TorchState.off:
            return IconButton(
              color: Colors.white,
              iconSize: 32.0,
              icon: const Icon(Icons.flash_off),
              onPressed: () async {
                await controller.toggleTorch();
              },
            );
          case TorchState.auto:
            return IconButton(
              color: Colors.white,
              iconSize: 32.0,
              icon: const Icon(Icons.flash_auto),
              onPressed: () async {
                await controller.toggleTorch();
              },
            );

          case TorchState.on:
            return IconButton(
              color: Colors.white,
              iconSize: 32.0,
              icon: const Icon(Icons.flash_on),
              onPressed: () async {
                await controller.toggleTorch();
              },
            );
          case TorchState.unavailable:
            return const SizedBox.square(
              dimension: 48.0,
              child: Icon(
                Icons.no_flash,
                size: 32.0,
                color: Colors.grey,
              ),
            );
        }
      },
    );
  }
}
