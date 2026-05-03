import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sn_progress_dialog/sn_progress_dialog.dart';
import 'package:welcome_flutter/constant/helper/navigation.dart';
import 'package:welcome_flutter/ui/scan_screen.dart';

import '../bloc/image_picker/image_picker_bloc.dart';
import '../constant/enums.dart';

import '../model/ticket_data.dart';

import 'widget/app_colors.dart';
import 'widget/measurements.dart';

class UpgradeTicketDetails extends StatefulWidget {
  const UpgradeTicketDetails({
    super.key,
    required this.data,
    required this.scanningType,
  });

  final TicketData data;
  final ScanningType scanningType;

  @override
  State<UpgradeTicketDetails> createState() => _UpgradeTicketDetailsState();
}

class _UpgradeTicketDetailsState extends State<UpgradeTicketDetails> {
  late TicketData data;
  late ScanningType scanningType;

  DateTime? timeexit;
  DateTime? timeentry;
  String? firstName;
  String? imageUrl;
  String? ticketType;
  String? badgeCode;
  String? lastName;

  bool isLoading = false;
  int selectedUpgradeIndex = -1;

  String? uploadedImage;
  String? selectedImage;

  bool isSelected = false;
  String? ticketTypeUpgrade;

  @override
  void initState() {
    super.initState();

    data = widget.data;
    badgeCode = data.badgeCode;
    scanningType = widget.scanningType;

    setSelectedImage();
  }

  Color get foregroundColor {
    if (data.is_child!) {
      return black;
    } else if (data.isVisitor) {
      return white;
    } else if (data.isExhibitor) {
      return white;
    } else if (data.is1stDayPass) {
      return white;
    } else if (data.stdInviteByExibitor) {
      return white;
    } else {
      return white;
    }
  }

  Color upGradeTextColor(int index) {
    if (data.upgradeTicketTypes[index].code == "onsite_multi_entry") {
      return multientryColor;
    } else if (data.upgradeTicketTypes[index].code == "onsite_single_entry") {
      return darkGreen;
    } else if (data.upgradeTicketTypes[index].code == "onsite_biz_pass") {
      return blue;
    } else {
      return black;
    }
  }

  String upgradeTypeCode(int index) {
    if (data.upgradeTicketTypes[index].code == "onsite_multi_entry") {
      return "onsite_multi_entry";
    } else if (data.upgradeTicketTypes[index].code == "onsite_single_entry") {
      return "onsite_single_entry";
    } else if (data.upgradeTicketTypes[index].code == "onsite_biz_pass") {
      return "onsite_biz_pass";
    } else {
      return "";
    }
  }

  String getIconAsset(String code, bool isSelected) {
    switch (code) {
      case "onsite_multi_entry":
        return isSelected
            ? "assets/images/alldaypass_white.png"
            : "assets/images/alldaypass_brown.png";

      case "onsite_single_entry":
        return isSelected
            ? "assets/images/singleentry_white.png"
            : "assets/images/singleentry_green.png";

      case "onsite_biz_pass":
        return isSelected
            ? "assets/images/businesspass_white.png"
            : "assets/images/businesspass_blue.png";

      default:
        return "assets/images/singleentry_green.png";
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
      return orange;
    } else if (data.isChildEntry) {
      return blue;
    } else if (data.isBizPass) {
      return blue;
    } else {
      return darkGreen;
    }
  }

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

  Future imageIconPress() async {
    context.read<ImageBloc>().add(UploadImageEvent(userId: data.userId!));
  }

  @override
  Widget build(BuildContext context) {
    final deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: Row(
          children: [
            IconButton(
              onPressed: () async {
                late SharedPreferences prefs;
                prefs = await SharedPreferences.getInstance();
                prefs.setString('isImageUpload', 'false');
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.arrow_back,
                color: foregroundColor,
              ),
            ),
          ],
        ),
        title: Text(
          'Visitor Details',
          style: TextStyle(
            color: foregroundColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: backgroundColor,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 🔼 Scrollable content (top)
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            data.isEntryExpired! && data.is1stDayPass
                                ? Container(
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(
                                          255, 207, 14, 7), // Background color
                                      borderRadius: BorderRadius.circular(
                                          30), // Rounded corners
                                      border: Border.all(
                                        color: red, // Border color
                                        width: 3, // Border width
                                      ),
                                    ),
                                  )
                                : const SizedBox(
                                    height: 1,
                                  ),
                            const Gap(defaultPadding / 2),
                            Container(
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: foregroundColor),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: Text(
                                  data.isChildEntry || data.isOnsiteChildEntry
                                      ? 'Child Badge'
                                      : data.isMultiEntry ||
                                              data.isOnsiteMultiEntry
                                          ? 'All day Badge'
                                          : data.isBizPass ||
                                                  data.isOnsiteBizPass
                                              ? 'Business Badge'
                                              : data.is1stDayPass &&
                                                      !data.isEntryExpired!
                                                  ? 'First day Badge'
                                                  : data.isSingleEntry ||
                                                          data.isOnsiteSingleEntry
                                                      ? 'Single entry Badge'
                                                      : data.stdInviteByExibitor
                                                          ? 'Invite Badge'
                                                          : data.isExhibitor
                                                              ? 'Exhibitor badge'
                                                              : '',
                                  style: TextStyle(
                                    color: backgroundColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const Gap(defaultPadding),
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 300,
                                    maxHeight: 300,
                                  ),
                                  width: deviceWidth / 3,
                                  height: deviceWidth / 3,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: selectedImage != null
                                        ? DecorationImage(
                                            image: NetworkImage(selectedImage!),
                                            fit: BoxFit.cover,
                                          )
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
                                          ),
                                        )
                                      : null,
                                ),
                                if (widget.scanningType == ScanningType.badge &&
                                    !kIsWeb)
                                  Transform.translate(
                                    offset: const Offset(8, 8),
                                    child: BlocConsumer<ImageBloc, ImageState>(
                                      listener: (context, state) async {
                                        if (state is ImageUploadSuccess) {
                                          setNetworkImage(state.imageUrl);
                                          late SharedPreferences prefs;
                                          prefs = await SharedPreferences
                                              .getInstance();
                                          prefs.setString(
                                              'isImageUpload', 'true');
                                        } else if (state
                                            is ImageUploadFailure) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Upload Failed: ${state.error}",
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      builder: (context, state) {
                                        if (state is ImageUploading) {
                                          return const CircularProgressIndicator();
                                        }

                                        return IconButton(
                                          icon: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: const BoxDecoration(
                                              color: white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.add_a_photo_rounded,
                                              color: darkGreen,
                                              size: 20,
                                            ),
                                          ),
                                          color: white,
                                          onPressed: imageIconPress,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                            const Gap(defaultPadding),
                            Text(
                              data.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: foregroundColor,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Gap(defaultPadding),
                            Text(
                              [
                                if (data.district != null &&
                                    data.district.isNotEmpty)
                                  data.district,
                                if (data.state != null && data.state.isNotEmpty)
                                  data.state,
                              ].where((part) => part.isNotEmpty).join(', '),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: foregroundColor,
                              ),
                            ),
                            const Gap(defaultPadding),
                            Container(
                              width: deviceWidth / 2,
                              decoration: BoxDecoration(
                                color: orangeDark,
                                border: Border.all(
                                  color: orangeDark,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      data.mobile,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: foregroundColor,
                                      ),
                                    ),
                                    (data.email?.isNotEmpty ?? false)
                                        ? Text(
                                            " /",
                                            style: TextStyle(
                                              color: foregroundColor,
                                            ),
                                          )
                                        : const SizedBox(),
                                    Text(
                                      (data.email?.isNotEmpty ?? false)
                                          ? data.email!
                                          : "",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: foregroundColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Gap(40),
                          ],
                        ),
                      ),
                      // Upgrade Ticket types
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          data.upgradeTicketTypes!.length > 0
                              ? Text(
                                  "Choose ticket for upgrade",
                                  style: TextStyle(
                                    color: white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : const SizedBox(),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: data.upgradeTicketTypes?.length ?? 0,
                            itemBuilder: (context, index) {
                              bool isItemSelected =
                                  selectedUpgradeIndex == index;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedUpgradeIndex = index;
                                    ticketTypeUpgrade = upgradeTypeCode(index);
                                  });
                                },
                                child: Container(
                                  height: 50,
                                  margin: const EdgeInsets.only(top: 20),
                                  decoration: BoxDecoration(
                                    color: isItemSelected
                                        ? upGradeTextColor(index)
                                        : white,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      // TEXT
                                      Text(
                                        data.upgradeTicketTypes![index].name,
                                        style: TextStyle(
                                          color: isItemSelected
                                              ? white
                                              : upGradeTextColor(index),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      // ICON (SMALL)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: Image.asset(
                                          getIconAsset(
                                            data.upgradeTicketTypes![index]
                                                .code,
                                            isItemSelected,
                                          ),
                                          height: 30,
                                          width: 30,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 🔽 Fixed bottom button
            bottomWidget(context, selectedUpgradeIndex != -1),
          ],
        ),
      ),
    );
  }

  Widget bottomWidget(BuildContext context, bool isSelected) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.only(
        bottom: 20,
        left: 20,
        right: 20,
      ),
      child: InkWell(
        onTap: () async {
          if (isSelected) {
            await push(
              context,
              ScanScreen(
                badgeCode: badgeCode ?? '',
                upgradeTicketType: ticketTypeUpgrade,
                scanType: ScanType.upgradeTicket,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select a ticket type to upgrade.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color:
                isSelected ? white : const Color.fromARGB(255, 234, 197, 168),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            'Scan to upgrade',
            style: TextStyle(
              color: orange,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}
