import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../constant/Environment.dart';
import '../../constant/constant.dart';
import 'web_image_picker_event.dart';
import 'web_image_picker_state.dart';

class WebImagePickerBloc
    extends Bloc<WebImagePickerEvent, WebImagePickerState> {
  final Dio dio;
  final ImagePicker picker;

  WebImagePickerBloc({Dio? dioClient})
      : dio = dioClient ?? Dio(),
        picker = ImagePicker(),
        super(ImageInitial()) {
    on<WebUploadImageEvent>(_onUploadImage);
  }

  Future<void> _onUploadImage(
      WebUploadImageEvent event, Emitter<WebImagePickerState> emit) async {
    emit(WebImageUploading());

    try {
      String? url;

      if (kIsWeb) {
        // ✅ WEB FLOW: bytes come from camera widget
        if (event.webImageBytes == null) {
          emit(const WebImageUploadFailure('No image bytes provided for web.'));
          return;
        }

        url = await _uploadImageBytesApi(
          userId: event.userId,
          bytes: event.webImageBytes!,
        );
      } else {
        // ✅ MOBILE FLOW: use ImagePicker + ImageCropper
        final pickerFile = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 10,
        );

        if (pickerFile == null) {
          emit(ImageInitial());
          return;
        }

        final croppedFile = await ImageCropper().cropImage(
          sourcePath: pickerFile.path,
          maxHeight: 500,
          maxWidth: 500,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        );

        if (croppedFile == null) {
          emit(ImageInitial());
          return;
        }

        url = await _uploadImageFileApi(
          userId: event.userId,
          imagePath: croppedFile.path,
        );
      }

      if (url != null) {
        emit(WebImageUploadSuccess(url));
      } else {
        emit(const WebImageUploadFailure("Upload failed"));
      }
    } catch (e, s) {
      log('Image Error $e');
      log('Image Stack $s');
      emit(WebImageUploadFailure(e.toString()));
    }
  }

  // 🔹 Mobile: upload from local file path
  Future<String?> _uploadImageFileApi({
    required String userId,
    required String imagePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(imagePath),
      });

      return _uploadCommon(userId: userId, formData: formData);
    } catch (e, s) {
      log('Upload File Error: $e');
      log('Upload File Stack: $s');
      return null;
    }
  }

  // 🔹 Web: upload from bytes (captured from camera)
  Future<String?> _uploadImageBytesApi({
    required String userId,
    required Uint8List bytes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: 'web_capture.jpg',
        ),
      });

      return _uploadCommon(userId: userId, formData: formData);
    } catch (e, s) {
      log('Upload Bytes Error: $e');
      log('Upload Bytes Stack: $s');
      return null;
    }
  }

  // 🔹 Common API call for file / bytes
  Future<String?> _uploadCommon({
    required String userId,
    required FormData formData,
  }) async {
    try {
      final baseurl = Environment.apiHost;
      final path =
          '$baseurl/upload_file/?type=image&get_color=0&create_bigthumb=0&create_smallthumb=0&user_id=$userId&dist=event_tickets';

      final response = await dio.post(
        path,
        data: formData,
        options: Options(
          headers: {
            'User-Agent': userAgent,
          },
        ),
      );

      if (response.statusCode == 200 && response.data['response_code'] == 0) {
        return response.data['data']['fileUrl'];
      }
    } catch (e, s) {
      log('Upload Common Error: $e');
      log('Upload Common Stack: $s');
    }

    return null;
  }
}
