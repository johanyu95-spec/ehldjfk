import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math.dart' as vm;
import '../../core/theme/app_colors.dart';

class VisualizerPainter extends CustomPainter {
  final List<double> frequencies;
  final double animationValue; // 0.0 to 1.0 for time-based animation
  final bool isDarkMode;

  VisualizerPainter({
    required this.frequencies,
    required this.animationValue,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Setup
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;
    final paint = Paint()
      ..color = isDarkMode ? AppColors.darkStone : AppColors.lightStone
      ..style = PaintingStyle.fill;

    // 2. Draw Ripples (Sand Garden effect)
    // We draw concentric circles that deform based on frequency data
    final rippleCount = 5;
    final baseRippleSpacing = maxRadius / (rippleCount + 2);

    for (int i = 0; i < rippleCount; i++) {
      final rippleIndex = i;
      final frequencyIndex =
          (i * frequencies.length / rippleCount).floor() % frequencies.length;
      final magnitude =
          frequencies.isNotEmpty ? frequencies[frequencyIndex] : 0.0;

      // Calculate radius with some "breathing" effect from audio
      double radius = baseRippleSpacing * (i + 2) + (magnitude * 20);

      // Add time-based wave movement
      radius += sin(animationValue * 2 * pi + i) * 5;

      final ripplePaint = Paint()
        ..color = (isDarkMode ? Colors.white : Colors.black)
            .withOpacity(0.05 + (0.1 * (1 - i / rippleCount)))
        ..style = PaintingStyle.stroke
        ..strokeWidth =
            2.0 + (magnitude * 3); // Thicker lines for louder sounds

      canvas.drawCircle(center, radius, ripplePaint);
    }

    // 3. Draw Central Sphere (Abstract Representation)
    // In a real 3D engine this would be a mesh. Here we use a gradient circle.
    final sphereRadius = baseRippleSpacing * 1.5;

    // Dynamic Sphere Color based on Audio
    // Mix Matcha Green with Stone color based on average volume
    double avgVolume = frequencies.isEmpty
        ? 0
        : frequencies.reduce((a, b) => a + b) / frequencies.length;
    Color sphereColor = Color.lerp(
            isDarkMode ? AppColors.darkStone : AppColors.lightStone,
            AppColors.matchaGreen,
            avgVolume * 2.0 // Boost sensitivity
            ) ??
        AppColors.matchaGreen;

    final spherePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          sphereColor.withOpacity(0.9),
          sphereColor.withOpacity(0.4),
        ],
        stops: const [0.2, 1.0],
        center: Alignment(-0.3, -0.3), // Light source offset
      ).createShader(Rect.fromCircle(center: center, radius: sphereRadius));

    canvas.drawCircle(center, sphereRadius, spherePaint);

    // Draw "Activity Particles" (Fireflies / Sand grains)
    final random = Random(
        42); // Fixed seed for consistent placement but we animate position
    int particleCount = 20;

    final particlePaint = Paint()
      ..color = AppColors.matchaGreen.withOpacity(0.8);

    for (int i = 0; i < particleCount; i++) {
      double angle = random.nextDouble() * 2 * pi +
          (animationValue * (i % 2 == 0 ? 1 : -1));
      double distance = sphereRadius +
          (random.nextDouble() * (maxRadius - sphereRadius)) *
              (0.5 + avgVolume);

      double particleSize = 2.0 + (avgVolume * 5 * random.nextDouble());

      Offset particleOffset =
          center + Offset(cos(angle) * distance, sin(angle) * distance);
      canvas.drawCircle(particleOffset, particleSize, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant VisualizerPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.frequencies != frequencies ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
