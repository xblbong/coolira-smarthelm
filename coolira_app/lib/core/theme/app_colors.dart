import 'package:flutter/material.dart';

/// Coolira Design System — Color Tokens
/// Clean Light theme dengan alert colors untuk IoT monitoring
abstract final class AppColors {
  // ─── Brand ───────────────────────────────────
  static const Color primary = Color(0xFF1A73E8);
  static const Color primaryDark = Color(0xFF1558B0);
  static const Color primaryLight = Color(0xFFE8F0FE);
  static const Color secondary = Color(0xFF00BFA5);
  static const Color secondaryDark = Color(0xFF009688);
  static const Color secondaryLight = Color(0xFFE0F7FA);

  // ─── Background & Surface ────────────────────
  static const Color background = Color(0xFFFAFBFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F4);
  static const Color divider = Color(0xFFE0E0E0);

  // ─── Text ────────────────────────────────────
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ─── Heat Index Alert (4 Level) ──────────────
  // Caution: ≥27°C
  static const Color heatCaution = Color(0xFFF9A825);
  // Extreme Caution: ≥32°C
  static const Color heatExtremeCaution = Color(0xFFFF8F00);
  // Danger: ≥39°C
  static const Color heatDanger = Color(0xFFE53935);
  // Extreme Danger: ≥52°C
  static const Color heatExtremeDanger = Color(0xFF6A1B9A);

  // ─── Solar / UV Index ────────────────────────
  static const Color solarLow = Color(0xFF4CAF50);       // UV 0-2
  static const Color solarModerate = Color(0xFFFF9800);   // UV 3-5
  static const Color solarHigh = Color(0xFFF44336);       // UV 6-7
  static const Color solarVeryHigh = Color(0xFF9C27B0);   // UV 8-10
  static const Color solarExtreme = Color(0xFF6A1B9A);    // UV 11+

  // ─── Fan Status ──────────────────────────────
  static const Color fanOn = Color(0xFF00BFA5);
  static const Color fanOff = Color(0xFF9CA3AF);
  static const Color fanAuto = Color(0xFF1A73E8);

  // ─── System ──────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // ─── Helpers ─────────────────────────────────

  /// Mendapatkan warna heat index berdasarkan suhu (°C)
  static Color getHeatIndexColor(double temperature) {
    if (temperature >= 52) return heatExtremeDanger;
    if (temperature >= 39) return heatDanger;
    if (temperature >= 32) return heatExtremeCaution;
    if (temperature >= 27) return heatCaution;
    return success; // Aman
  }

  /// Mendapatkan label heat index berdasarkan suhu
  static String getHeatIndexLabel(double temperature) {
    if (temperature >= 52) return 'Extreme Danger';
    if (temperature >= 39) return 'Danger';
    if (temperature >= 32) return 'Extreme Caution';
    if (temperature >= 27) return 'Caution';
    return 'Normal';
  }

  /// Mendapatkan warna UV index
  static Color getSolarColor(int uvIndex) {
    if (uvIndex >= 11) return solarExtreme;
    if (uvIndex >= 8) return solarVeryHigh;
    if (uvIndex >= 6) return solarHigh;
    if (uvIndex >= 3) return solarModerate;
    return solarLow;
  }

  /// Mendapatkan warna fan status
  static Color getFanStatusColor(bool isOn, bool isAuto) {
    if (isAuto) return fanAuto;
    if (isOn) return fanOn;
    return fanOff;
  }
}
