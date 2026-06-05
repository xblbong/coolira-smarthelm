import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/ble/ble_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/providers/ble_provider.dart';
import '../data/providers/dashboard_provider.dart';
import 'widgets/dual_gauge_widget.dart';
import 'widgets/fan_speed_card.dart';

/// Dashboard Screen — Halaman utama Coolira
///
/// Menampilkan:
/// - Header dengan status koneksi BLE (real)
/// - Dual Gauge (Suhu & Kelembapan) dari ESP32
/// - Fan Speed Indicator Card dari ESP32
/// - Heat Index badge
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final connectionState = dashboard.connectionState;
    final isConnected = connectionState == BleConnectionState.connected;

    // Data dari BLE atau fallback dummy
    final telemetry = dashboard.telemetry;
    final fan = dashboard.fanStatus;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: const Icon(
                Icons.security_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Text('Coolira'),
          ],
        ),
        actions: [
          // Status koneksi BLE (real state)
          _ConnectionBadge(
            connectionState: connectionState,
            onTap: () => _handleConnectionTap(ref, connectionState),
          ),
          const SizedBox(width: AppSpacing.lg),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xl),

            // ─── Section: Monitoring ──────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Text(
                    'Live Monitoring',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  // Live indicator (hanya jika terkoneksi & ada data)
                  if (isConnected && telemetry != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'LIVE',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ─── Content: tergantung state ────────
            if (connectionState == BleConnectionState.scanning ||
                connectionState == BleConnectionState.connecting)
              _buildLoadingState(connectionState)
            else if (connectionState == BleConnectionState.error ||
                dashboard.error != null)
              _buildErrorState(dashboard.error ?? 'Unknown error')
            else if (telemetry == null)
              _buildDisconnectedState()
            else ...[
              // ─── Dual Gauge (Suhu & Kelembapan) ───
              DualGaugeWidget(
                temperature: telemetry.temperature,
                humidity: telemetry.humidity,
              ),

              const SizedBox(height: AppSpacing.xl),

              // ─── Section: Fan Control ─────────────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Cooling System',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // ─── Fan Speed Card ───────────────────
              FanSpeedCard(
                fanOn: fan?.fanOn ?? false,
                fanSpeed: fan?.fanSpeed ?? 0,
                autoMode: fan?.autoMode ?? false,
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ─── Timestamp ────────────────────────
              Center(
                child: Text(
                  'Last update: ${_formatTime(telemetry.recordedAt)}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  /// Handle tap pada connection badge
  void _handleConnectionTap(
      WidgetRef ref, BleConnectionState state) {
    final notifier = ref.read(bleConnectionProvider.notifier);
    if (state == BleConnectionState.connected) {
      notifier.disconnect();
    } else if (state == BleConnectionState.disconnected ||
        state == BleConnectionState.error) {
      notifier.scanAndConnect();
    }
  }

  /// Loading state saat scanning/connecting
  Widget _buildLoadingState(BleConnectionState state) {
    final label = state == BleConnectionState.scanning
        ? 'Scanning for COOLIRA devices...'
        : 'Connecting...';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              label,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Error state
  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Connection Error',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              textAlign: TextAlign.center,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Tap the Bluetooth icon to retry',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Disconnected state — prompt untuk connect
  Widget _buildDisconnectedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          children: [
            const Icon(
              Icons.bluetooth_disabled_rounded,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No Device Connected',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tap the Bluetooth icon to scan\nfor COOLIRA helmet devices',
              textAlign: TextAlign.center,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}

/// Badge status koneksi BLE di AppBar
class _ConnectionBadge extends StatelessWidget {
  final BleConnectionState connectionState;
  final VoidCallback onTap;

  const _ConnectionBadge({
    required this.connectionState,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isConnected = connectionState == BleConnectionState.connected;
    final isScanning = connectionState == BleConnectionState.scanning ||
        connectionState == BleConnectionState.connecting;

    final color = isConnected
        ? AppColors.success
        : isScanning
            ? AppColors.warning
            : AppColors.error;
    final label = isConnected
        ? 'Connected'
        : isScanning
            ? 'Scanning'
            : 'Disconnected';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: AppSpacing.borderRadiusPill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isScanning)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                ),
              )
            else
              Icon(
                isConnected
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled,
                size: 14,
                color: color,
              ),
            const SizedBox(width: 4),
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
      ),
    );
  }
}
