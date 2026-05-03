part of 'image_picker_bloc.dart';

abstract class ImageState {}

class ImageInitial extends ImageState {}

class ImageUploading extends ImageState {}

class ImageUploadSuccess extends ImageState {
  final String imageUrl;

  ImageUploadSuccess(this.imageUrl);
}

class ImageUploadFailure extends ImageState {
  final String error;

  ImageUploadFailure(this.error);
}
