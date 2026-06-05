import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Card indikator kecepatan kipas
///
/// Menampilkan:
/// - Ikon kipas (berputar saat ON)
/// - Label "Fan Speed"
/// - Progress bar (0-255 PWM → 0-100%)
/// - Speed text: "75%"
/// - Auto mode badge
/// - Status indicator (On/Off/Auto)
class FanSpeedCard extends StatefulWidget {
  final bool fanOn;
  final int fanSpeed; // 0-255 PWM
  final bool autoMode;

  const FanSpeedCard({
    super.key,
    required this.fanOn,
    required this.fanSpeed,
    required this.autoMode,
  });

  @override
  State<FanSpeedCard> createState() => _FanSpeedCardState();
}

class _FanSpeedCardState extends State<FanSpeedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(FanSpeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fanOn != widget.fanOn) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    if (widget.fanOn) {
      _rotationController.repeat();
    } else {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speedPercent = widget.fanSpeed / 255;
    final statusColor = AppColors.getFanStatusColor(
      widget.fanOn,
      widget.autoMode,
    );
    final statusLabel = widget.autoMode
        ? 'AUTO'
        : widget.fanOn
            ? 'ON'
            : 'OFF';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSpacing.borderRadiusSm,
          boxShadow: AppSpacing.shadowCard,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: Icon + Title + Status Badge ───
            Row(
              children: [
                // Animated Fan Icon
                AnimatedBuilder(
                  animation: _rotationController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotationController.value * 2 * 3.14159,
                      child: child,
                    );
                  },
                  child: Icon(
                    Icons.air_rounded,
                    size: 28,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fan Speed',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Helmet cooling system',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                _StatusBadge(
                  label: statusLabel,
                  color: statusColor,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // ─── Speed Bar ────────────────────────────
            Row(
              children: [
                // Ikon kecil
                Icon(
                  Icons.speed_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.sm),
                // Progress Bar
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppSpacing.borderRadiusPill,
                    child: LinearProgressIndicator(
                      value: speedPercent,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Speed Text
                Text(
                  '${(speedPercent * 100).round()}%',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // ─── Footer: PWM Value + Auto Mode ────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PWM: ${widget.fanSpeed}/255',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
                if (widget.autoMode)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: AppSpacing.borderRadiusPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_mode_rounded,
                          size: 12,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'AUTO MODE',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge status kecil (ON / OFF / AUTO)
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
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
      child: Text(
        label,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
