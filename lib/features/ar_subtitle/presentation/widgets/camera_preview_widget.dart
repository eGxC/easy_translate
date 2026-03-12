import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Widget that displays camera preview with proper aspect ratio
///
/// Handles camera preview orientation and scaling to fill the screen
/// while maintaining aspect ratio.
class CameraPreviewWidget extends StatelessWidget {
  final CameraController cameraController;
  final bool isCameraInitialized;

  const CameraPreviewWidget({
    super.key,
    required this.cameraController,
    required this.isCameraInitialized,
  });

  @override
  Widget build(BuildContext context) {
    if (!isCameraInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }

    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          // Width and height are swapped to account for device orientation
          // Camera preview rotates 90°, so we swap dimensions to maintain aspect ratio
          width: cameraController.value.previewSize?.height ?? 0,
          height: cameraController.value.previewSize?.width ?? 0,
          child: CameraPreview(cameraController),
        ),
      ),
    );
  }
}
