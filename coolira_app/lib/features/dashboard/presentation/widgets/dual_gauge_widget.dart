import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'arc_gauge_painter.dart';

/// Widget Dual Gauge — menampilkan Suhu dan Kelembapan berdampingan
///
/// Layout:
/// ┌──────────────┬──────────────┐
/// │  🌡️ SUHU     │  💧 HUMIDITY │
/// │   [Gauge]    │   [Gauge]    │
/// │   33.5°C     │   72.0%      │
/// │  [HeatBadge] │              │
/// └──────────────┴──────────────┘
class DualGaugeWidget extends StatelessWidget {
  final double temperature;
  final double humidity;
  final double tempMin;
  final double tempMax;
  final double humMin;
  final double humMax;

  const DualGaugeWidget({
    super.key,
    required this.temperature,
    required this.humidity,
    this.tempMin = 0,
    this.tempMax = 60,
    this.humMin = 0,
    this.humMax = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          // Suhu Gauge
          Expanded(
            child: _GaugeCard(
              label: 'TEMPERATURE',
              value: temperature,
              unit: '°C',
              icon: Icons.thermostat_rounded,
              valueColor: AppColors.getHeatIndexColor(temperature),
              minValue: tempMin,
              maxValue: tempMax,
              showHeatBadge: true,
            ),
          ),
          const SizedBox(width: AppSpacing.gaugeSpacing),
          // Kelembapan Gauge
          Expanded(
            child: _GaugeCard(
              label: 'HUMIDITY',
              value: humidity,
              unit: '%',
              icon: Icons.water_drop_rounded,
              valueColor: AppColors.secondary,
              minValue: humMin,
              maxValue: humMax,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card individual untuk satu gauge
class _GaugeCard extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final IconData icon;
  final Color valueColor;
  final double minValue;
  final double maxValue;
  final bool showHeatBadge;

  const _GaugeCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.valueColor,
    required this.minValue,
    required this.maxValue,
    this.showHeatBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusSm,
        boxShadow: AppSpacing.shadowCard,
      ),
      child: Column(
        children: [
          // Label + Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: valueColor),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Gauge
          SizedBox(
            width: AppSpacing.gaugeWidth,
            height: AppSpacing.gaugeHeight,
            child: CustomPaint(
              painter: ArcGaugePainter(
                value: value,
                minValue: minValue,
                maxValue: maxValue,
                valueColor: valueColor,
              ),
            ),
          ),

          // Value Text
          const SizedBox(height: AppSpacing.sm),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value.toStringAsFixed(1),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.0,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Heat Index Badge (hanya untuk suhu)
          if (showHeatBadge) ...[
            const SizedBox(height: AppSpacing.sm),
            _HeatIndexBadge(temperature: value),
          ],
        ],
      ),
    );
  }
}

/// Badge yang menampilkan level Heat Index
class _HeatIndexBadge extends StatelessWidget {
  final double temperature;

  const _HeatIndexBadge({required this.temperature});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getHeatIndexColor(temperature);
    final label = AppColors.getHeatIndexLabel(temperature);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppSpacing.borderRadiusPill,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
