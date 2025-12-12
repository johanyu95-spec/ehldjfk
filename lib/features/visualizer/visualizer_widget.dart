import 'package:flutter/material.dart';
import 'visualizer_painter.dart';

class VisualizerWidget extends StatefulWidget {
  final List<double> frequencies;
  final bool isPlaying;

  const VisualizerWidget({
    super.key,
    required this.frequencies,
    required this.isPlaying,
  });

  @override
  State<VisualizerWidget> createState() => _VisualizerWidgetState();
}

class _VisualizerWidgetState extends State<VisualizerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(VisualizerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        if (!_controller.isAnimating) _controller.repeat();
      } else {
        // Optionally stop animation or keep it slow
        // _controller.stop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: VisualizerPainter(
              frequencies: widget.frequencies,
              animationValue: _controller.value,
              isDarkMode: isDark,
            ),
          );
        },
      ),
    );
  }
}
