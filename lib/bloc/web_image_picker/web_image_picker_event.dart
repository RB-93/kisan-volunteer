import 'dart:typed_data';

import 'package:equatable/equatable.dart';

abstract class WebImagePickerEvent extends Equatable {
  const WebImagePickerEvent();

  @override
  List<Object?> get props => [];
}

/// Single event for both mobile & web
class WebUploadImageEvent extends WebImagePickerEvent {
  final String userId;

  /// For Web: Pass captured bytes (from camera)
  final Uint8List? webImageBytes;

  const WebUploadImageEvent({
    required this.userId,
    this.webImageBytes,
  });

  @override
  List<Object?> get props => [userId, webImageBytes];
}
