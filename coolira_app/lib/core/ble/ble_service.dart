import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'ble_constants.dart';
import 'ble_packet_parser.dart';

/// Status koneksi BLE
enum BleConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  error,
}

/// Result dari scanning
class BleScanResult {
  final BluetoothDevice device;
  final int rssi;
  final String name;

  const BleScanResult({
    required this.device,
    required this.rssi,
    required this.name,
  });
}

/// Service BLE untuk komunikasi dengan ESP32 Coolira
///
/// Mengelola:
/// - Scanning perangkat COOLIRA
/// - Koneksi & disconnect
/// - Subscribe ke telemetry & fan status characteristics
/// - Write command kipas ke ESP32
class BleService {
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _telemetryChar;
  BluetoothCharacteristic? _fanStatusChar;
  StreamSubscription<List<int>>? _telemetrySubscription;
  StreamSubscription<List<int>>? _fanStatusSubscription;

  /// Device yang sedang terkoneksi
  BluetoothDevice? get connectedDevice => _connectedDevice;

  /// Apakah sedang terkoneksi
  bool get isConnected => _connectedDevice != null;

  /// Scan perangkat COOLIRA
  ///
  /// Returns stream hasil scan yang nama-nya diawali [BleConstants.deviceNamePrefix]
  Stream<BleScanResult> scanForDevices() async* {
    // Request permissions dulu
    final hasPermission = await _requestPermissions();
    if (!hasPermission) {
      throw BleServiceException('Bluetooth permission ditolak');
    }

    // Pastikan adapter menyala
    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      throw BleServiceException('Bluetooth tidak aktif');
    }

    // Mulai scan
    await FlutterBluePlus.startScan(
      timeout: BleConstants.scanTimeout,
      androidUsesFineLocation: true,
    );

    // Listen hasil scan via onScanResults stream
    await for (final results in FlutterBluePlus.onScanResults) {
      for (final result in results) {
        final name = result.advertisementData.advName;
        if (name.isNotEmpty &&
            name.toUpperCase().startsWith(BleConstants.deviceNamePrefix)) {
          yield BleScanResult(
            device: result.device,
            rssi: result.rssi,
            name: name,
          );
        }
      }
    }
  }

  /// Koneksi ke perangkat COOLIRA
  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      // Disconnect dulu jika ada koneksi lama
      await disconnect();

      // Koneksi
      await device.connect(
        timeout: BleConstants.connectionTimeout,
        autoConnect: false,
        license: License.nonprofit,
      );
      _connectedDevice = device;

      // Discover services
      final services = await device.discoverServices();

      // Cari Coolira service
      final service = services.firstWhere(
        (s) => s.uuid.str.toLowerCase() ==
            BleConstants.serviceUuid.toLowerCase(),
        orElse: () => throw BleServiceException(
          'Coolira service tidak ditemukan',
        ),
      );

      // Cari characteristics
      for (final char in service.characteristics) {
        if (char.uuid.str.toLowerCase() ==
            BleConstants.telemetryCharUuid.toLowerCase()) {
          _telemetryChar = char;
        } else if (char.uuid.str.toLowerCase() ==
            BleConstants.fanStatusCharUuid.toLowerCase()) {
          _fanStatusChar = char;
        }
      }

      if (_telemetryChar == null) {
        throw BleServiceException('Telemetry characteristic tidak ditemukan');
      }

      // Listen disconnect
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _cleanup();
        }
      });

      return true;
    } catch (e) {
      _cleanup();
      rethrow;
    }
  }

  /// Subscribe ke data telemetri (notify)
  ///
  /// Returns stream [ParsedTelemetry] setiap ESP32 mengirim data baru
  Stream<ParsedTelemetry> subscribeTelemetry() async* {
    if (_telemetryChar == null) {
      throw BleServiceException('Tidak terkoneksi — telemetry char null');
    }

    // Enable notify
    await _telemetryChar!.setNotifyValue(true);

    // Buat stream controller untuk handle parsing
    yield* _telemetryChar!.lastValueStream
        .where((data) => data.isNotEmpty)
        .map((data) {
      try {
        return BlePacketParser.parseTelemetry(data);
      } catch (e) {
        debugPrint('Telemetry parse error: $e');
        return null;
      }
    })
        .where((parsed) => parsed != null)
        .cast<ParsedTelemetry>();
  }

  /// Subscribe ke status kipas (notify)
  ///
  /// Returns stream [ParsedFanStatus] setiap ESP32 mengirim data baru
  Stream<ParsedFanStatus> subscribeFanStatus() async* {
    if (_fanStatusChar == null) {
      throw BleServiceException('Tidak terkoneksi — fan status char null');
    }

    // Enable notify
    await _fanStatusChar!.setNotifyValue(true);

    yield* _fanStatusChar!.lastValueStream
        .where((data) => data.isNotEmpty)
        .map((data) {
      try {
        return BlePacketParser.parseFanStatus(data);
      } catch (e) {
        debugPrint('Fan status parse error: $e');
        return null;
      }
    })
        .where((parsed) => parsed != null)
        .cast<ParsedFanStatus>();
  }

  /// Kirim command kipas ke ESP32
  ///
  /// [mode]: OFF, LOW, MEDIUM, HIGH
  /// [speed]: override PWM (opsional)
  /// [auto]: mode otomatis
  Future<void> writeFanCommand(
    FanMode mode, {
    int? speed,
    bool auto = false,
  }) async {
    if (_fanStatusChar == null) {
      throw BleServiceException('Tidak terkoneksi — fan status char null');
    }

    final packet = BlePacketParser.buildFanCommand(mode, speed: speed, auto: auto);
    await _fanStatusChar!.write(packet);
  }

  /// Baca data telemetri terbaru (one-shot read)
  Future<ParsedTelemetry> readTelemetry() async {
    if (_telemetryChar == null) {
      throw BleServiceException('Tidak terkoneksi — telemetry char null');
    }

    final data = await _telemetryChar!.read();
    return BlePacketParser.parseTelemetry(data);
  }

  /// Baca status kipas terbaru (one-shot read)
  Future<ParsedFanStatus> readFanStatus() async {
    if (_fanStatusChar == null) {
      throw BleServiceException('Tidak terkoneksi — fan status char null');
    }

    final data = await _fanStatusChar!.read();
    return BlePacketParser.parseFanStatus(data);
  }

  /// Disconnect dari perangkat
  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      try {
        await _connectedDevice!.disconnect();
      } catch (_) {}
    }
    _cleanup();
  }

  /// Bersihkan state internal
  void _cleanup() {
    _telemetrySubscription?.cancel();
    _fanStatusSubscription?.cancel();
    _telemetrySubscription = null;
    _fanStatusSubscription = null;
    _telemetryChar = null;
    _fanStatusChar = null;
    _connectedDevice = null;
  }

  /// Request Bluetooth permissions
  Future<bool> _requestPermissions() async {
    // flutter_blue_plus handle permission request otomatis saat scan
    // Tapi kita bisa check adapter state dulu
    if (await FlutterBluePlus.isSupported == false) {
      return false;
    }
    return true;
  }

  /// Dispose resources
  void dispose() {
    disconnect();
  }
}

/// Exception untuk BLE service errors
class BleServiceException implements Exception {
  final String message;
  const BleServiceException(this.message);

  @override
  String toString() => 'BleServiceException: $message';
}
