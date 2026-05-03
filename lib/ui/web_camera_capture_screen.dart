import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/image_picker/image_picker_bloc.dart';
import '../bloc/web_image_picker/web_image_picker_bloc.dart';
import '../bloc/web_image_picker/web_image_picker_state.dart';

class WebCameraCaptureScreen extends StatefulWidget {
  const WebCameraCaptureScreen({
    super.key,
    required this.userId,
  });

  final int userId;

  @override
  State<WebCameraCaptureScreen> createState() => _WebCameraCaptureScreenState();
}

class _WebCameraCaptureScreenState extends State<WebCameraCaptureScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  Uint8List? _capturedBytes;
  bool _isInitializing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      _initializeControllerFuture = _controller!.initialize();
      await _initializeControllerFuture;

      if (!mounted) return;
      setState(() {
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _error = 'Failed to initialize camera: $e';
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _captureAndUpload() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      await _initializeControllerFuture;
      final XFile file = await _controller!.takePicture();
      final Uint8List bytes = await file.readAsBytes();

      setState(() {
        _capturedBytes = bytes;
      });

      // 🔥 Dispatch to BLoC for upload
      context.read<ImageBloc>().add(
            UploadImageEvent(userId: widget.userId),
          );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error capturing photo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(child: Text(_error!)),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: Text('Camera not available')),
      );
    }

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Capture Photo (Web)'),
        ),
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: CameraPreview(_controller!),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              flex: 1,
              child: BlocConsumer<WebImagePickerBloc, WebImagePickerState>(
                listener: (context, state) {
                  if (state is WebImageUploadSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Upload success: ${state.imageUrl}'),
                      ),
                    );
                  } else if (state is WebImageUploadFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Upload failed: ${state.message}'),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (_capturedBytes == null) {
                    return const Center(
                      child: Text('No image captured yet'),
                    );
                  }
      
                  return Column(
                    children: [
                      Expanded(
                        child: Image.memory(
                          _capturedBytes!,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (state is ImageUploading)
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: _captureAndUpload,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Click & Upload'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
