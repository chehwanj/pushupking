import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseMatcher {
  /// Returns true if the current pose matches the target pose within a threshold.
  /// The threshold is the average pixel distance between corresponding landmarks.
  static bool isMatch(Pose current, Pose target, double threshold) {
    double totalDistance = 0;
    int count = 0;

    // List of landmarks to compare
    final landmarks = [
      PoseLandmarkType.nose,
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.rightElbow,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.rightWrist,
      PoseLandmarkType.leftHip,
      PoseLandmarkType.rightHip,
      PoseLandmarkType.leftKnee,
      PoseLandmarkType.rightKnee,
      PoseLandmarkType.leftAnkle,
      PoseLandmarkType.rightAnkle,
    ];

    for (var type in landmarks) {
      final currentLandmark = current.landmarks[type];
      final targetLandmark = target.landmarks[type];

      if (currentLandmark != null && targetLandmark != null) {
        totalDistance += _distance(currentLandmark, targetLandmark);
        count++;
      }
    }

    if (count == 0) return false;

    double avgDistance = totalDistance / count;
    // Lower distance means better match
    return avgDistance < threshold;
  }

  static double _distance(PoseLandmark p1, PoseLandmark p2) {
    return sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));
  }
}
