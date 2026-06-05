import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// CustomPainter untuk Arc Gauge (semi-circle)
///
/// Menggambar gauge setengah lingkaran (180°) dengan:
/// - Background track (abu-abu)
/// - Value arc (berwarna sesuai nilai)
/// - Gradasi warna dari min ke max
class ArcGaugePainter extends CustomPainter {
  final double value; // Nilai saat ini
  final double minValue; // Nilai minimum
  final double maxValue; // Nilai maximum
  final Color valueColor; // Warna arc nilai
  final Color? trackColor; // Warna track background
  final double strokeWidth; // Ketebalan arc
  final bool useGradient; // Gunakan gradient?

  ArcGaugePainter({
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.valueColor,
    this.trackColor,
    this.strokeWidth = AppSpacing.gaugeStrokeWidth,
    this.useGradient = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = min(size.width / 2, size.height) - strokeWidth / 2;

    // ─── Background Track ────────────────────────
    final trackPaint = Paint()
      ..color = trackColor ?? AppColors.surfaceVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, // Start: 180° (kiri)
      pi, // Sweep: 180° (setengah lingkaran)
      false,
      trackPaint,
    );

    // ─── Value Arc ───────────────────────────────
    final progress = ((value - minValue) / (maxValue - minValue)).clamp(0.0, 1.0);
    final sweepAngle = pi * progress;

    final valuePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (useGradient) {
      // Gradient dari warna aman ke warna value
      valuePaint.shader = SweepGradient(
        startAngle: pi,
        endAngle: pi + sweepAngle,
        colors: [
          AppColors.success,
          valueColor,
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    } else {
      valuePaint.color = valueColor;
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, // Start: 180° (kiri)
      sweepAngle,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant ArcGaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.valueColor != valueColor;
  }
}
