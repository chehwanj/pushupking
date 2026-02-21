import 'package:camera/camera.dart';

class CameraHelper {
  static Future<List<CameraDescription>> getCameras() async {
    return await availableCameras();
  }

  static Future<CameraController> initializeCamera(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21, // Android friendly
    );
    await controller.initialize();
    return controller;
  }
}
