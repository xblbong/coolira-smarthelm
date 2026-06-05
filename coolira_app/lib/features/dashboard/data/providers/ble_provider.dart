import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/ble/ble_service.dart';
import '../../../../core/ble/ble_packet_parser.dart';

// ─── BLE Service Provider (singleton) ──────────
final bleServiceProvider = Provider<BleService>((ref) {
  final service = BleService();
  ref.onDispose(() => service.dispose());
  return service;
});

// ─── Connection State ──────────────────────────

/// State koneksi BLE
class BleConnectionNotifier extends StateNotifier<BleConnectionState> {
  final BleService _service;

  BleConnectionNotifier(this._service) : super(BleConnectionState.disconnected);

  /// Scan dan koneksi ke perangkat COOLIRA pertama yang ditemukan
  Future<void> scanAndConnect() async {
    state = BleConnectionState.scanning;

    try {
      await for (final result in _service.scanForDevices()) {
        // Koneksi ke perangkat pertama yang ditemukan
        state = BleConnectionState.connecting;
        final connected = await _service.connectToDevice(result.device);
        if (connected) {
          state = BleConnectionState.connected;
          return;
        }
      }
      // Tidak ditemukan
      state = BleConnectionState.disconnected;
    } catch (e) {
      state = BleConnectionState.error;
    }
  }

  /// Disconnect dari perangkat
  Future<void> disconnect() async {
    await _service.disconnect();
    state = BleConnectionState.disconnected;
  }
}

final bleConnectionProvider =
    StateNotifierProvider<BleConnectionNotifier, BleConnectionState>((ref) {
  final service = ref.watch(bleServiceProvider);
  return BleConnectionNotifier(service);
});

// ─── Telemetry Stream ──────────────────────────

/// Stream data telemetri dari ESP32
final telemetryStreamProvider = StreamProvider<ParsedTelemetry>((ref) {
  final service = ref.watch(bleServiceProvider);
  final connectionState = ref.watch(bleConnectionProvider);

  if (connectionState != BleConnectionState.connected) {
    return const Stream.empty();
  }

  try {
    return service.subscribeTelemetry();
  } catch (e) {
    return Stream.error(e);
  }
});

// ─── Fan Status Stream ─────────────────────────

/// Stream status kipas dari ESP32
final fanStatusStreamProvider = StreamProvider<ParsedFanStatus>((ref) {
  final service = ref.watch(bleServiceProvider);
  final connectionState = ref.watch(bleConnectionProvider);

  if (connectionState != BleConnectionState.connected) {
    return const Stream.empty();
  }

  try {
    return service.subscribeFanStatus();
  } catch (e) {
    return Stream.error(e);
  }
});

// ─── Fan Command ───────────────────────────────

/// Provider untuk mengirim command kipas ke ESP32
final fanCommandProvider = Provider<FanCommand>((ref) {
  final service = ref.watch(bleServiceProvider);
  return FanCommand(service);
});

class FanCommand {
  final BleService _service;
  const FanCommand(this._service);

  Future<void> setMode(FanMode mode, {bool auto = false}) {
    return _service.writeFanCommand(mode, auto: auto);
  }

  Future<void> setOff() => setMode(FanMode.off);
  Future<void> setLow() => setMode(FanMode.low);
  Future<void> setMedium() => setMode(FanMode.medium);
  Future<void> setHigh() => setMode(FanMode.high);
  Future<void> setAuto() => setMode(FanMode.medium, auto: true);
}
