part of 'image_picker_bloc.dart';

abstract class ImageEvent {}

class UploadImageEvent extends ImageEvent {
  final int userId;

  UploadImageEvent({required this.userId});
}
