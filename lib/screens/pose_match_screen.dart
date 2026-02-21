import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:pushupking/utils/pose_matcher.dart';
import 'package:pushupking/utils/pose_painter.dart';

class PoseMatchScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const PoseMatchScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  State<PoseMatchScreen> createState() => _PoseMatchScreenState();
}

class _PoseMatchScreenState extends State<PoseMatchScreen> {
  CameraController? _controller;
  PoseDetector? _poseDetector;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  List<Pose> _poses = [];
  Pose? _targetPose;
  int _cameraIndex = 0;
  InputImageRotation _rotation = InputImageRotation.rotation0deg;

  // Auto-capture variables
  bool _isAutoCaptureEnabled = false;
  DateTime? _matchStartTime;
  static const int _matchDurationMs = 1000; // 1 second hold to capture

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initializePoseDetector();
  }

  void _initializeCamera() async {
    if (widget.cameras.isEmpty) return;

    final camera = widget.cameras[_cameraIndex];
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    try {
      await _controller!.initialize();
      if (!mounted) return;

      // Determine rotation once
      final sensorOrientation = camera.sensorOrientation;
      if (Platform.isAndroid) {
         _rotation = InputImageRotationValue.fromRawValue(sensorOrientation) ?? InputImageRotation.rotation0deg;
      } else if (Platform.isIOS) {
         _rotation = InputImageRotationValue.fromRawValue(sensorOrientation) ?? InputImageRotation.rotation0deg;
      }

      setState(() {
        _isCameraInitialized = true;
      });

      _controller!.startImageStream(_processImage);
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  void _initializePoseDetector() {
    final options = PoseDetectorOptions(mode: PoseDetectionMode.stream);
    _poseDetector = PoseDetector(options: options);
  }

  Future<void> _processImage(CameraImage image) async {
    if (_isProcessing || !_isCameraInitialized || _controller == null) return;
    _isProcessing = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }

      final poses = await _poseDetector!.processImage(inputImage);
      if (mounted) {
        setState(() {
          _poses = poses;
          _checkMatch(poses);
        });
      }
    } catch (e) {
      debugPrint('Error processing image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_controller == null) return null;

    final camera = widget.cameras[_cameraIndex];
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[_controller!.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        // front-facing
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        // back-facing
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);

    // Validate format
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
          // In some cases format might be different, but we proceed with caution or return null
          // return null;
    }

    if (image.planes.isEmpty) return null;

    // Concatenate planes
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());

    final inputImageMetadata = InputImageMetadata(
      size: imageSize,
      rotation: rotation,
      format: format ?? InputImageFormat.nv21,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: inputImageMetadata);
  }

  final _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  void _checkMatch(List<Pose> poses) {
    if (poses.isEmpty || _targetPose == null) {
      _matchStartTime = null;
      return;
    }

    final currentPose = poses.first;
    // Check match
    bool isMatch = PoseMatcher.isMatch(currentPose, _targetPose!, 30.0); // 30 pixels threshold

    if (isMatch) {
      if (_matchStartTime == null) {
        _matchStartTime = DateTime.now();
      } else {
        final duration = DateTime.now().difference(_matchStartTime!);
        if (duration.inMilliseconds >= _matchDurationMs) {
          _triggerCapture();
          _matchStartTime = null; // Reset to prevent loop
        }
      }
    } else {
      _matchStartTime = null;
    }
  }

  void _triggerCapture() async {
    if (!_isAutoCaptureEnabled || _controller == null || !_controller!.value.isInitialized) return;

    // Prevent multiple triggers
    setState(() {
      _isAutoCaptureEnabled = false;
    });

    try {
      await _controller!.stopImageStream(); // Must stop stream before taking picture on some devices
      final XFile file = await _controller!.takePicture();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Photo Saved: ${file.path}')),
        );

        // Resume stream
        await _controller!.startImageStream(_processImage);
      }
    } catch (e) {
      debugPrint('Error capturing photo: $e');
    } finally {
      if (mounted) {
        // Re-enable capture after a delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isAutoCaptureEnabled = true;
            });
          }
        });
      }
    }
  }

  void _onSetTarget() {
    if (_poses.isNotEmpty) {
      setState(() {
        _targetPose = _poses.first;
        _isAutoCaptureEnabled = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target Pose Set! Align nicely.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pose detected.')),
      );
    }
  }

  void _onClearTarget() {
    setState(() {
      _targetPose = null;
      _isAutoCaptureEnabled = false;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _poseDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized || _controller == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Calculate scale to fit camera preview
    // Note: This is simplified. Proper aspect ratio handling is needed.
    // For now assuming full screen coverage or basic center fit.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual Influencer Camera'),
        actions: [
          if (_targetPose != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _onClearTarget,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),

          // Current Pose
          if (_poses.isNotEmpty)
            CustomPaint(
              painter: PosePainter(
                _poses,
                Size(_controller!.value.previewSize!.height, _controller!.value.previewSize!.width),
                _rotation,
                color: Colors.green,
              ),
            ),

          // Target Pose (Ghost)
          if (_targetPose != null)
            CustomPaint(
              painter: PosePainter(
                [_targetPose!],
                Size(_controller!.value.previewSize!.height, _controller!.value.previewSize!.width),
                _rotation,
                color: Colors.red.withValues(alpha: 0.5),
              ),
            ),

          // Match Feedback
          if (_matchStartTime != null)
             Positioned(
               bottom: 100,
               left: 0,
               right: 0,
               child: Center(
                 child: Container(
                   padding: const EdgeInsets.all(16),
                   decoration: BoxDecoration(
                     color: Colors.blueAccent.withValues(alpha: 0.8),
                     borderRadius: BorderRadius.circular(8),
                   ),
                   child: const Text(
                     'HOLD STILL...',
                     style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                   ),
                 ),
               ),
             ),

           // Instructions
           if (_targetPose == null)
              Positioned(
               bottom: 100,
               left: 0,
               right: 0,
               child: Center(
                 child: Container(
                   padding: const EdgeInsets.all(8),
                   color: Colors.black54,
                   child: const Text(
                     'Stand in frame and press Set Target',
                     style: TextStyle(color: Colors.white),
                   ),
                 ),
               ),
             ),
        ],
      ),
      floatingActionButton: _targetPose == null
          ? FloatingActionButton(
              onPressed: _onSetTarget,
              child: const Icon(Icons.camera),
            )
          : null, // Hide button when target is set to avoid confusion, or use it for manual capture
    );
  }
}
