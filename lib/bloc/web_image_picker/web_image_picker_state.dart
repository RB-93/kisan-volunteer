import 'package:equatable/equatable.dart';

abstract class WebImagePickerState extends Equatable {
  const WebImagePickerState();

  @override
  List<Object?> get props => [];
}

class ImageInitial extends WebImagePickerState {}

class WebImageUploading extends WebImagePickerState {}

class WebImageUploadSuccess extends WebImagePickerState {
  final String imageUrl;

  const WebImageUploadSuccess(this.imageUrl);

  @override
  List<Object?> get props => [imageUrl];
}

class WebImageUploadFailure extends WebImagePickerState {
  final String message;

  const WebImageUploadFailure(this.message);

  @override
  List<Object?> get props => [message];
}
