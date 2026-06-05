import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Coolira Design System — Text Styles
/// Font: JetBrains Mono (monospace, techy IoT feel)
///
/// Line-height calculation:
/// Flutter `height` = CSS line-height / font-size
/// Contoh: font 16px, line-height 24px → height: 1.5
abstract final class AppTextStyles {
  static TextStyle get _base => GoogleFonts.jetBrainsMono();

  // ─── Heading ─────────────────────────────────

  /// 28px, Bold, line-height 36px → height: 1.29
  static TextStyle get h1 => _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 36 / 28, // 1.29
        color: AppColors.textPrimary,
      );

  /// 24px, Bold, line-height 32px → height: 1.33
  static TextStyle get h2 => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24, // 1.33
        color: AppColors.textPrimary,
      );

  /// 20px, SemiBold, line-height 28px → height: 1.40
  static TextStyle get h3 => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20, // 1.40
        color: AppColors.textPrimary,
      );

  // ─── Body ────────────────────────────────────

  /// 16px, Regular, line-height 24px → height: 1.50
  static TextStyle get body1 => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16, // 1.50
        color: AppColors.textPrimary,
      );

  /// 14px, Regular, line-height 20px → height: 1.43
  static TextStyle get body2 => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14, // 1.43
        color: AppColors.textSecondary,
      );

  // ─── Small ───────────────────────────────────

  /// 12px, Regular, line-height 16px → height: 1.33
  static TextStyle get caption => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12, // 1.33
        color: AppColors.textTertiary,
      );

  /// 10px, Medium, line-height 14px → height: 1.40
  static TextStyle get overline => _base.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 14 / 10, // 1.40
        color: AppColors.textTertiary,
        letterSpacing: 0.5,
      );

  // ─── Gauge Specific ──────────────────────────

  /// 48px, Bold, line-height 56px → height: 1.17
  /// Digunakan untuk angka besar pada gauge
  static TextStyle get gaugeValue => _base.copyWith(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 56 / 48, // 1.17
        color: AppColors.textPrimary,
      );

  /// 14px, Medium, line-height 18px → height: 1.29
  /// Digunakan untuk label di bawah gauge value
  static TextStyle get gaugeLabel => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 18 / 14, // 1.29
        color: AppColors.textSecondary,
      );

  // ─── Card Specific ───────────────────────────

  /// 16px, SemiBold — Card title
  static TextStyle get cardTitle => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16, // 1.50
        color: AppColors.textPrimary,
      );

  /// 12px, Medium — Card subtitle / badge
  static TextStyle get cardBadge => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12, // 1.33
      );

  // ─── Alert ───────────────────────────────────

  /// Style untuk alert badge dengan warna tertentu
  static TextStyle alertBadge(Color color) => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12, // 1.33
        color: color,
      );
}
