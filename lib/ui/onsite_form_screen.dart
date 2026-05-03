import 'dart:developer';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart' show Printing;
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;
import 'package:welcome_flutter/bloc/web_image_picker/web_image_picker_event.dart'
    show WebUploadImageEvent;
import 'package:welcome_flutter/bloc/web_image_picker/web_image_picker_state.dart'
    show WebImagePickerState, WebImageUploadSuccess, WebImageUploadFailure;

import '../bloc/image_picker/image_picker_bloc.dart';
import '../bloc/issue_onsite_badge/issue_onsite_badge_bloc.dart';
import '../bloc/onsite_data_entry/data_entry_bloc.dart';
import '../bloc/onsite_data_entry/data_entry_event.dart';
import '../bloc/web_image_picker/web_image_picker_bloc.dart';
import '../constant/constant.dart';
import '../constant/enums.dart';
import '../constant/helper/navigation.dart';
import '../constant/helper/pop_up.dart';
import '../constant/helper/state_city.dart';
import '../main.dart';
import '../model/data_entry_obj.dart';
import '../model/prefill_user.dart';
import '../service/ticket_pdf_service.dart';
import 'scan_screen.dart';
import 'widget/app_colors.dart';
import 'widget/measurements.dart';

enum PassType {
  visitor,
  delegates,
  farmerDelegates,
}

String passtypeToString(PassType passType) {
  switch (passType) {
    case PassType.visitor:
      return 'Visitor';
    case PassType.delegates:
      return 'Delegates';
    case PassType.farmerDelegates:
      return 'Farmer Delegates';
  }
}

PassType stringToPasstype(String str) {
  switch (str) {
    case 'Visitor':
      return PassType.visitor;
    case 'Delegates':
      return PassType.delegates;
    case 'Farmer Delegates':
      return PassType.farmerDelegates;
    default:
      throw 'Passtype not defined for : $str';
  }
}

class OnsiteFormScreen extends StatefulWidget {
  const OnsiteFormScreen(
      {super.key,
      required this.mobile,
      this.firstName = '',
      this.lastName = '',
      this.state,
      this.ticketType = '',
      this.district});

  final String firstName;
  final String lastName;

  final String mobile;
  final String ticketType;
  final String? state;
  final String? district;

  @override
  State<OnsiteFormScreen> createState() => _OnsiteFormScreenState();

  factory OnsiteFormScreen.prefil(
      {required PrefillUser user,
      required String ticketType,
      required String mobile}) {
    return OnsiteFormScreen(
      firstName: user.firstName,
      lastName: user.lastnName,
      mobile: mobile,
      state: user.state,
      ticketType: ticketType,
      district: user.city,
    );
  }
}

class _OnsiteFormScreenState extends State<OnsiteFormScreen> {
  int selectedStateIndex = 0;
  int selectedDistrictIndex = 0;
  late SharedPreferences prefs;

  String get selectedState => statesList[selectedStateIndex];
  String get selectedDistrict =>
      distList[selectedStateIndex][selectedDistrictIndex];

  final _formKey = GlobalKey<FormState>();

  PassType selectedPassType = PassType.visitor;

  /// Text Controllers
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController orgController = TextEditingController();
  TextEditingController designationController = TextEditingController();

  String? occupationString;

  /// Last uploaded image URL (for avatar + sending with obj if needed)
  String? _uploadedImageUrl;

  /// Webcam inline state (web only)
  bool _showCameraPreview = false;
  CameraController? _cameraController;
  Future<void>? _cameraInitFuture;
  Uint8List? _capturedImageBytes;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    prefillControllers();
  }

  @override
  void dispose() {
    _disposeCamera();
    firstNameController.dispose();
    lastNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    orgController.dispose();
    designationController.dispose();
    super.dispose();
  }

  void prefillControllers() {
    firstNameController = TextEditingController(text: widget.firstName);
    lastNameController = TextEditingController(text: widget.lastName);
    mobileController = TextEditingController(text: widget.mobile);

    if (widget.state == null) {
      return;
    }

    try {
      selectedStateIndex =
          statesList.indexWhere((element) => element == widget.state);
      selectedDistrictIndex = distList[selectedStateIndex]
          .indexWhere((element) => element == widget.district);
      if (selectedStateIndex == -1) {
        selectedStateIndex = 0;
        selectedDistrictIndex = 0;
      }
      if (selectedDistrictIndex == -1) {
        selectedDistrictIndex = 0;
      }
    } catch (e) {
      print(e);
      selectedStateIndex = 0;
      selectedDistrictIndex = 0;
    }
  }

  late String currentUserId;

  // =======================
  // Webcam inline functions
  // =======================

  Future<void> _initWebCamera() async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      _cameraInitFuture = _cameraController!.initialize();
      await _cameraInitFuture;
    } catch (e, s) {
      log('Camera init error: $e');
      log('Camera init stack: $s');
      if (mounted) {
        showSnack(context, 'Failed to open camera: $e');
      }
    }
  }

  void _disposeCamera() {
    _cameraController?.dispose();
    _cameraController = null;
    _cameraInitFuture = null;
  }

  Future<void> _captureAndUploadInline() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final file = await _cameraController!.takePicture();
      final bytes = await file.readAsBytes();

      setState(() {
        _capturedImageBytes = bytes;
        _showCameraPreview = false;
      });

      _disposeCamera();

      prefs = await SharedPreferences.getInstance();
      currentUserId = prefs.getString('userID') ?? '';

      // 🔥 Dispatch to WebImagePickerBloc for upload (web path)
      context.read<WebImagePickerBloc>().add(
            WebUploadImageEvent(
              userId: currentUserId,
              webImageBytes: bytes,
            ),
          );
    } catch (e, s) {
      log('Capture error: $e');
      log('Capture stack: $s');
      if (mounted) {
        showSnack(context, 'Error capturing photo: $e');
      }
    }
  }

  /// New: upload from gallery (Android/iOS/Web)
  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();

      prefs = await SharedPreferences.getInstance();
      currentUserId = prefs.getString('userID') ?? '';

      context.read<WebImagePickerBloc>().add(
            WebUploadImageEvent(
              userId: currentUserId,
              webImageBytes: bytes,
            ),
          );
    } catch (e, s) {
      log('Gallery pick error: $e');
      log('Gallery pick stack: $s');
      if (mounted) {
        showSnack(context, 'Failed to pick image: $e');
      }
    }
  }

  void _onImageTap() async {
    if (kIsWeb) {
      // Open inline webcam preview
      await _initWebCamera();
      if (!mounted) return;
      setState(() {
        _showCameraPreview = true;
      });
    } else {
      prefs = await SharedPreferences.getInstance();
      currentUserId = prefs.getString('userID') ?? '';
      // Mobile: open camera + cropper through WebImagePickerBloc
      context.read<WebImagePickerBloc>().add(
            WebUploadImageEvent(userId: currentUserId),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool shouldPop = true;
    return WillPopScope(
      onWillPop: () async {
        return shouldPop;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: darkGreen,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: white,
              ),
              onPressed: () {
                pop(context);
              },
            ),
            title: const Text(
              'Enter the data',
              style: TextStyle(color: white),
            ),
          ),
          bottomNavigationBar: Container(
            height: 80,
            color: white,
            child: InkWell(
              onTap: scanBadge,
              child: Container(
                margin: const EdgeInsets.all(defaultPadding / 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: darkGreen,
                  borderRadius: defaultCircularBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 2,
                      color: black.withOpacity(0.3),
                    )
                  ],
                ),
                child: const Text(
                  'SCAN BADGE QR',
                  style: TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Gap(defaultPadding / 2),
                    (kIsWeb &&
                            (selectedTypeCode == 'multi_entry' ||
                                selectedTypeCode == 'biz_pass' ||
                                selectedTypeCode == 'kisan_team'))
                        ? Column(
                            children: [
                              BlocConsumer<WebImagePickerBloc,
                                  WebImagePickerState>(
                                listener: (context, state) {
                                  if (state is WebImageUploadSuccess) {
                                    _uploadedImageUrl = state.imageUrl;
                                    // showSnack(
                                    //     context, 'Photo uploaded successfully');
                                    setState(() {});
                                  } else if (state is WebImageUploadFailure) {
                                    showSnack(context,
                                        'Image upload failed: ${state.message}');
                                  }
                                },
                                builder: (context, state) {
                                  Widget inner;
        
                                  if (state is ImageUploading) {
                                    inner = const SizedBox(
                                      width: 80,
                                      height: 80,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  } else if (_uploadedImageUrl != null) {
                                    inner = CircleAvatar(
                                      radius: 40,
                                      backgroundImage:
                                          NetworkImage(_uploadedImageUrl!),
                                    );
                                  } else {
                                    inner = const Icon(
                                      Icons.camera_alt,
                                      size: 40,
                                      color: darkGreen,
                                    );
                                  }
        
                                  return Column(
                                    children: [
                                      InkWell(
                                        onTap: _onImageTap,
                                        child: CircleAvatar(
                                          radius: 45,
                                          backgroundColor: Colors.grey.shade200,
                                          child: inner,
                                        ),
                                      ),
        
                                      // 🔹 Edit button shown when image already uploaded
                                      if (_uploadedImageUrl != null)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8.0),
                                          child: TextButton.icon(
                                            onPressed: _onImageTap,
                                            icon:
                                                const Icon(Icons.edit, size: 18),
                                            label: const Text('Edit photo'),
                                            style: TextButton.styleFrom(
                                              foregroundColor: darkGreen,
                                            ),
                                          ),
                                        ),
        
                                      const SizedBox(height: 8),
        
                                      // 🔸 New: Click photo + Upload from gallery
                                      Wrap(
                                        spacing: 8,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          TextButton.icon(
                                            onPressed: _onImageTap,
                                            icon: const Icon(Icons.camera_alt,
                                                size: 18),
                                            label: const Text('Click photo'),
                                          ),
                                          TextButton.icon(
                                            onPressed: _pickFromGallery,
                                            icon: const Icon(Icons.photo_library,
                                                size: 18),
                                            label:
                                                const Text('Upload from gallery'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              ),
                              if (kIsWeb && _showCameraPreview)
                                Column(
                                  children: [
                                    const SizedBox(height: 16),
                                    FutureBuilder(
                                      future: _cameraInitFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState !=
                                            ConnectionState.done) {
                                          return const CircularProgressIndicator();
                                        }
                                        if (_cameraController == null) {
                                          return const Text(
                                              'Camera not available');
                                        }
                                        return SizedBox(
                                          height: 300,
                                          width: 300,
                                          child:
                                              CameraPreview(_cameraController!),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    ElevatedButton.icon(
                                      onPressed: _captureAndUploadInline,
                                      icon: const Icon(Icons.camera_alt),
                                      label: const Text('Click & Upload'),
                                    ),
                                  ],
                                ),
                            ],
                          )
                        : const SizedBox.shrink(),
                    const Gap(defaultPadding),
                    RoundTextField(
                      controller: mobileController,
                      labelText: 'Mobile Number',
                      readOnly: true,
                      prefix: const Text('🇮🇳 +91 '),
                      textAlign: TextAlign.center,
                      suffix: InkWell(
                        child: const Icon(Icons.edit),
                        onTap: () {
                          pop(context);
                        },
                      ),
                    ),
                    RoundTextField(
                      controller: firstNameController,
                      labelText: 'First Name *',
                      keyboardType: TextInputType.name,
                      inputFormaters: [
                        LengthLimitingTextInputFormatter(40),
                        FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]")),
                      ],
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'First Name is required';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    RoundTextField(
                      controller: lastNameController,
                      labelText: 'Last Name *',
                      keyboardType: TextInputType.name,
                      inputFormaters: [
                        LengthLimitingTextInputFormatter(40),
                        FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]")),
                      ],
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Last Name is required';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    RoundTextField(
                      controller: emailController,
                      labelText: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      inputFormaters: [
                        LengthLimitingTextInputFormatter(254),
                      ],
                      textInputAction: TextInputAction.next,
                      validator: (val) {
                        if (val != null && val.trim().isNotEmpty) {
                          const regex = r'^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9.-]+$';
                          bool isValid = RegExp(regex).hasMatch(val);
                          bool isValidPackage = EmailValidator.validate(val);
        
                          if (!isValid || !isValidPackage) {
                            return 'Invalid Email';
                          }
                        }
                        return null;
                      },
                      textCapitalization: TextCapitalization.none,
                    ),
                    RoundDropdown(
                      value: selectedState,
                      strList: statesList,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedStateIndex = statesList.indexOf(val);
                            selectedDistrictIndex =
                                0; // Reset district when state changes
                          });
                        }
                      },
                      labelText: 'State',
                    ),
                    RoundDropdown(
                      value: selectedDistrict,
                      strList: distList[selectedStateIndex],
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'District is required';
                        }
                        return null;
                      },
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedDistrictIndex =
                                distList[selectedStateIndex].indexOf(val);
                          });
                        }
                      },
                      labelText: 'District',
                    ),
                    RoundTextField(
                      controller: designationController,
                      labelText: 'Designation',
                      inputFormaters: [
                        LengthLimitingTextInputFormatter(50),
                      ],
                    ),
                    const SizedBox(height: 20),
                    (kIsWeb &&
                            (selectedTypeCode == 'multi_entry' ||
                                selectedTypeCode == 'biz_pass' ||
                                selectedTypeCode == 'kisan_team'))
                        ? Center(
                            child: FilledButton(
                              onPressed: () => _onPrint(),
                              child: const Text('Print Badge Info'),
                            ),
                          )
                        : const SizedBox(
                            height: 1,
                          ),
                  ],
                ),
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
      final String? imageUrl = _uploadedImageUrl;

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
      final pdfBytes = await buildBadgeInfoAreaPdf(
        fullName:
            "${firstNameController.text.trim()} ${lastNameController.text.trim()}",
        designation: "",
        companyName: "",
        profileImageBytes: imageBytes,
      );

      // 3. Open the print dialog
      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
      );
    } catch (e, st) {
      debugPrint('Print error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to print badge: $e')),
        );
      }
    }
  }

  scanBadge() {
    if (_formKey.currentState!.validate()) {
      final obj = makeObj();
      context.read<DataEntryBloc>().add(SetDataEntryObjEvent(obj));
      var child = selectedTypeCode == "child_single_entry" ? 1 : 0;
      if (selectedTypeCode == "kisan_team") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider<IssueOnsiteBadgeBloc>(
                create: (context) => IssueOnsiteBadgeBloc(apiService: getIt()),
                child: ScanScreen(
                  scanType: ScanType.kisanTeam,
                  onsiteType: onsiteType,
                  ticketTypeOnsite: "kisan_team",
                  isChild: child,
                )),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider<IssueOnsiteBadgeBloc>(
                create: (context) => IssueOnsiteBadgeBloc(apiService: getIt()),
                child: ScanScreen(
                  scanType: ScanType.issueOnsiteBadge,
                  onsiteType: onsiteType,
                  ticketTypeOnsite: widget.ticketType,
                  isChild: child,
                )),
          ),
        );
      }
    } else {
      showSnack(context, 'Please fill all the required fields');
    }
  }

  OnsiteType get onsiteType {
    switch (selectedPassType) {
      case PassType.visitor:
        return OnsiteType.visitor;
      case PassType.delegates:
        return OnsiteType.delegates;
      case PassType.farmerDelegates:
        return OnsiteType.exhibitor;
    }
  }

  DataEntryObj makeObj() {
    DataEntryObj obj = DataEntryObj.initial();

    obj = obj.copyWith(firstName: firstNameController.text.trim());
    obj = obj.copyWith(lastName: lastNameController.text.trim());
    obj = obj.copyWith(mobile: mobileController.text.trim());

    if (emailController.text.trim().isNotEmpty) {
      obj = obj.copyWith(email: emailController.text.trim());
    }
    if (orgController.text.trim().isNotEmpty) {
      obj = obj.copyWith(organisation: orgController.text.trim());
    }
    if (designationController.text.trim().isNotEmpty) {
      obj = obj.copyWith(designation: designationController.text.trim());
    }

    obj = obj.copyWith(state: selectedState);
    obj = obj.copyWith(district: selectedDistrict);
    obj = obj.copyWith(imageUrl: _uploadedImageUrl);

    return obj;
  }
}

class RoundDropdown extends StatelessWidget {
  const RoundDropdown({
    super.key,
    required this.value,
    required this.strList,
    required this.onChanged,
    required this.labelText,
    this.validator,
  });

  final String value;

  final List<String> strList;
  final String labelText;

  final Function(String?) onChanged;

  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: defaultPadding),
      child: DropdownButtonFormField<String>(
        value: value,
        validator: validator,
        items: strList
            .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          labelText: labelText, // ✅ use the parameter
        ),
        style: const TextStyle(
          color: darkGreen,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class RoundTextField extends StatelessWidget {
  const RoundTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.keyboardType,
    this.inputFormaters,
    this.validator,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.words,
    this.readOnly = false,
    this.prefix,
    this.suffix,
    this.textAlign = TextAlign.start,
  });
  final TextEditingController controller;
  final String labelText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormaters;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  final TextCapitalization textCapitalization;

  final bool readOnly;
  final Widget? prefix;
  final Widget? suffix;

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: defaultPadding),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(
          color: darkGreen,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        textAlign: textAlign,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: labelText,
          prefix: prefix,
          suffixIcon: suffix,
        ),
        keyboardType: keyboardType,
        inputFormatters: inputFormaters,
        validator: validator,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        readOnly: readOnly,
      ),
    );
  }
}

class OccupationSelector extends StatefulWidget {
  const OccupationSelector({
    super.key,
    required this.onChanged,
  });

  @override
  State<OccupationSelector> createState() => _OccupationSelectorState();

  final ValueChanged<List<String>> onChanged;
}

class _OccupationSelectorState extends State<OccupationSelector> {
  List occupations = [];
  final Map<String, bool> omap = {};

  void getoccupations() {}

  void formOccupationsMap() {
    for (final i in occupations) {
      omap[i] = false;
    }
  }

  void notify() {
    final List<String> selected = [];

    for (final i in omap.entries) {
      if (i.value) {
        selected.add(i.key);
      }
    }

    log('Selected : $selected');

    widget.onChanged(selected);
  }

  @override
  void initState() {
    super.initState();
    getoccupations();
    formOccupationsMap();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [],
    );
  }
}
