import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/ble/ble_packet_parser.dart';
import '../../../../core/ble/ble_service.dart';
import '../../domain/models/telemetry_data.dart';
import 'ble_provider.dart';

/// Combined dashboard data dari BLE streams
class DashboardState {
  final TelemetryData? telemetry;
  final FanStatusData? fanStatus;
  final BleConnectionState connectionState;
  final String? error;

  const DashboardState({
    this.telemetry,
    this.fanStatus,
    this.connectionState = BleConnectionState.disconnected,
    this.error,
  });

  DashboardState copyWith({
    TelemetryData? telemetry,
    FanStatusData? fanStatus,
    BleConnectionState? connectionState,
    String? error,
  }) {
    return DashboardState(
      telemetry: telemetry ?? this.telemetry,
      fanStatus: fanStatus ?? this.fanStatus,
      connectionState: connectionState ?? this.connectionState,
      error: error,
    );
  }

  /// Apakah data tersedia
  bool get hasData => telemetry != null && fanStatus != null;
}

/// Provider utama dashboard — menggabungkan telemetry + fan status
///
/// Saat BLE belum terkoneksi, tampilkan data demo agar UI bisa di-preview.
/// Setelah BLE terkoneksi, data real dari ESP32 akan menggantikan data demo.
final dashboardProvider = Provider<DashboardState>((ref) {
  final connectionState = ref.watch(bleConnectionProvider);
  final telemetryAsync = ref.watch(telemetryStreamProvider);
  final fanStatusAsync = ref.watch(fanStatusStreamProvider);

  // Default: pakai data demo agar UI langsung tampil
  final dummy = DashboardData.dummy();
  var state = DashboardState(
    connectionState: connectionState,
    telemetry: dummy.telemetry,
    fanStatus: dummy.fanStatus,
  );

  // Jika BLE terkoneksi, override dengan data real
  if (connectionState == BleConnectionState.connected) {
    telemetryAsync.whenData((parsed) {
      state = state.copyWith(
        telemetry: TelemetryData(
          helmetId: 'COOLIRA-001',
          temperature: parsed.temperature,
          humidity: parsed.humidity,
          heatIndex: parsed.heatIndex,
          recordedAt: parsed.timestamp,
        ),
      );
    });

    fanStatusAsync.whenData((parsed) {
      state = state.copyWith(
        fanStatus: FanStatusData(
          helmetId: 'COOLIRA-001',
          fanOn: parsed.mode != FanMode.off,
          fanSpeed: parsed.speed,
          autoMode: parsed.autoMode,
          recordedAt: parsed.timestamp,
        ),
      );
    });

    // Handle errors
    if (telemetryAsync.hasError) {
      state = state.copyWith(error: telemetryAsync.error.toString());
    } else if (fanStatusAsync.hasError) {
      state = state.copyWith(error: fanStatusAsync.error.toString());
    }
  }

  return state;
});
