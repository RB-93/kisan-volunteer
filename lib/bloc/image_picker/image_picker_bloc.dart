import 'dart:developer';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../constant/Environment.dart';
import '../../constant/constant.dart';

part 'image_picker_event.dart';
part 'image_picker_state.dart';

class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final Dio dio;
  final ImagePicker picker;

  ImageBloc({Dio? dioClient})
      : dio = dioClient ?? Dio(),
        picker = ImagePicker(),
        super(ImageInitial()) {
    on<UploadImageEvent>(_onUploadImage);
  }

  Future<void> _onUploadImage(
      UploadImageEvent event, Emitter<ImageState> emit) async {
    emit(ImageUploading());

    try {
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

      final url = await _uploadImageApi(
        userId: event.userId,
        imagePath: croppedFile.path,
      );

      if (url != null) {
        emit(ImageUploadSuccess(url));
      } else {
        emit(ImageUploadFailure("Upload failed"));
      }
    } catch (e, s) {
      log('Image Error $e');
      log('Image Stack $s');
      emit(ImageUploadFailure(e.toString()));
    }
  }

  Future<String?> _uploadImageApi({
    required int userId,
    required String imagePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(imagePath),
      });

      var baseurl = Environment.apiHost;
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
      log('Upload Error: $e');
      log('Upload Stack: $s');
    }
    return null;
  }
}
