class FeedbackService {
  String getFeedback(Map<String, dynamic> analysis) {
    if (analysis.containsKey('error')) {
      return analysis['error'];
    }

    final averageElbowAngle = analysis['averageElbowAngle'];
    final averageKneeAngle = analysis['averageKneeAngle'];
    final averageBackStraightness = analysis['averageBackStraightness'];

    String feedback = "";

    if (averageElbowAngle > 150) {
      feedback += "Great extension! Your arm is nice and straight, which will give you a lot of power.\n";
    } else if (averageElbowAngle > 100) {
      feedback += "Good job, but try to extend your arm a bit more to generate more power.\n";
    } else {
      feedback += "Keep your elbow up! A higher elbow will help you get more power and control.\n";
    }

    if (averageKneeAngle > 160) {
      feedback += "Excellent knee bend! This will help you stay balanced and powerful.\n";
    } else if (averageKneeAngle > 120) {
      feedback += "Good knee bend, but try to get a little lower for more stability.\n";
    } else {
      feedback += "Bend your knees more! A good knee bend is crucial for balance and power.\n";
    }

    if (averageBackStraightness > 0.8) {
      feedback += "Your back is nice and straight! This is great for stability and rotation.";
    } else {
      feedback += "Try to keep your back straighter. A straight back will help you rotate more effectively and prevent injuries.";
    }

    return feedback;
  }

  double calculateScore(Map<String, dynamic> analysis) {
    if (analysis.containsKey('error')) {
      return 0.0;
    }

    final averageElbowAngle = analysis['averageElbowAngle'];
    final averageKneeAngle = analysis['averageKneeAngle'];
    final averageBackStraightness = analysis['averageBackStraightness'];

    // Normalize each metric to a score from 0 to 1
    final elbowScore = (averageElbowAngle / 180).clamp(0.0, 1.0);
    final kneeScore = (averageKneeAngle / 180).clamp(0.0, 1.0);
    final backScore = averageBackStraightness.clamp(0.0, 1.0);

    // Combine the scores with different weights
    return (elbowScore * 0.4 + kneeScore * 0.3 + backScore * 0.3) * 100;
  }
}
