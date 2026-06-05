import 'ble_constants.dart';

/// Coolira BLE Binary Packet Parser
///
/// Mem-parse data biner dari ESP32 ke dalam model aplikasi.
///
/// ## Telemetry Packet (11 bytes)
/// | Offset | Size | Field       | Type   | Description                    |
/// |--------|------|-------------|--------|--------------------------------|
/// | 0      | 1    | header      | uint8  | 0x01 = telemetry               |
/// | 1      | 2    | temperature | int16  | Suhu × 10 (33.5°C = 335)      |
/// | 3      | 2    | humidity    | uint16 | Kelembapan × 10 (72.0% = 720) |
/// | 5      | 2    | heatIndex   | int16  | Heat index × 10               |
/// | 7      | 2    | battery     | uint16 | Voltage × 1000 (3.7V = 3700)  |
/// | 9      | 2    | checksum    | uint16 | XOR semua byte sebelumnya      |
///
/// ## Fan Status Packet (5 bytes)
/// | Offset | Size | Field    | Type   | Description                     |
/// |--------|------|----------|--------|---------------------------------|
/// | 0      | 1    | header   | uint8  | 0x02 = fan status               |
/// | 1      | 1    | mode     | uint8  | 0=OFF, 1=LOW, 2=MEDIUM, 3=HIGH |
/// | 2      | 1    | speed    | uint8  | PWM 0-255                       |
/// | 3      | 1    | auto     | uint8  | 0=manual, 1=auto                |
/// | 4      | 1    | checksum | uint8  | XOR semua byte sebelumnya       |

/// Hasil parsing data telemetri
class ParsedTelemetry {
  final double temperature; // °C
  final double humidity; // %
  final double heatIndex; // °C
  final double batteryVoltage; // V
  final DateTime timestamp;

  const ParsedTelemetry({
    required this.temperature,
    required this.humidity,
    required this.heatIndex,
    required this.batteryVoltage,
    required this.timestamp,
  });

  @override
  String toString() =>
      'Telemetry(temp=$temperature°C, hum=$humidity%, hi=$heatIndex°C, bat=$batteryVoltage V)';
}

/// Mode kipas
enum FanMode {
  off(0, 'OFF', 0),
  low(1, 'LOW', 85),
  medium(2, 'MEDIUM', 170),
  high(3, 'HIGH', 255);

  final int value;
  final String label;
  final int defaultSpeed;

  const FanMode(this.value, this.label, this.defaultSpeed);

  /// Parse dari byte value
  static FanMode fromValue(int value) {
    return FanMode.values.firstWhere(
      (m) => m.value == value,
      orElse: () => FanMode.off,
    );
  }
}

/// Hasil parsing status kipas
class ParsedFanStatus {
  final FanMode mode;
  final int speed; // PWM 0-255
  final bool autoMode;
  final DateTime timestamp;

  const ParsedFanStatus({
    required this.mode,
    required this.speed,
    required this.autoMode,
    required this.timestamp,
  });

  /// Persentase kecepatan (0-100)
  double get speedPercent => (speed / 255) * 100;

  @override
  String toString() =>
      'FanStatus(mode=${mode.label}, speed=$speed, auto=$autoMode)';
}

/// Exception untuk packet yang tidak valid
class BlePacketException implements Exception {
  final String message;
  const BlePacketException(this.message);

  @override
  String toString() => 'BlePacketException: $message';
}

/// Parser untuk data biner BLE
abstract final class BlePacketParser {
  /// Parse telemetry packet (11 bytes)
  ///
  /// Format: [header][temp_lo][temp_hi][hum_lo][hum_hi][hi_lo][hi_hi][bat_lo][bat_hi][crc_lo][crc_hi]
  static ParsedTelemetry parseTelemetry(List<int> data) {
    if (data.length < BleConstants.telemetryPacketSize) {
      throw BlePacketException(
        'Telemetry packet too short: ${data.length} < ${BleConstants.telemetryPacketSize}',
      );
    }

    // Validasi header
    if (data[0] != BleConstants.telemetryHeader) {
      throw BlePacketException(
        'Invalid telemetry header: 0x${data[0].toRadixString(16)}',
      );
    }

    // Parse values (little-endian)
    final rawTemp = _toInt16(data[1], data[2]);
    final rawHum = _toUint16(data[3], data[4]);
    final rawHi = _toInt16(data[5], data[6]);
    final rawBat = _toUint16(data[7], data[8]);

    // Validasi checksum (XOR bytes 0-8)
    final expectedCrc = _toUint16(data[9], data[10]);
    final actualCrc = _calculateChecksum16(data, 0, 9);
    if (expectedCrc != actualCrc) {
      throw BlePacketException(
        'Telemetry checksum mismatch: expected=$expectedCrc, actual=$actualCrc',
      );
    }

    return ParsedTelemetry(
      temperature: rawTemp / 10.0,
      humidity: rawHum / 10.0,
      heatIndex: rawHi / 10.0,
      batteryVoltage: rawBat / 1000.0,
      timestamp: DateTime.now(),
    );
  }

  /// Parse fan status packet (5 bytes)
  ///
  /// Format: [header][mode][speed][auto][crc]
  static ParsedFanStatus parseFanStatus(List<int> data) {
    if (data.length < BleConstants.fanStatusPacketSize) {
      throw BlePacketException(
        'Fan status packet too short: ${data.length} < ${BleConstants.fanStatusPacketSize}',
      );
    }

    // Validasi header
    if (data[0] != BleConstants.fanStatusHeader) {
      throw BlePacketException(
        'Invalid fan status header: 0x${data[0].toRadixString(16)}',
      );
    }

    final mode = FanMode.fromValue(data[1]);
    final speed = data[2];
    final autoMode = data[3] == 1;

    // Validasi checksum (XOR bytes 0-3)
    final expectedCrc = data[4];
    final actualCrc = _calculateChecksum8(data, 0, 4);
    if (expectedCrc != actualCrc) {
      throw BlePacketException(
        'Fan status checksum mismatch: expected=$expectedCrc, actual=$actualCrc',
      );
    }

    return ParsedFanStatus(
      mode: mode,
      speed: speed.clamp(0, 255),
      autoMode: autoMode,
      timestamp: DateTime.now(),
    );
  }

  /// Build fan command packet untuk dikirim ke ESP32
  ///
  /// Returns: [0x02, mode, speed, auto, checksum]
  static List<int> buildFanCommand(FanMode mode, {int? speed, bool auto = false}) {
    final cmdSpeed = speed ?? mode.defaultSpeed;
    final bytes = [BleConstants.fanStatusHeader, mode.value, cmdSpeed, auto ? 1 : 0];
    final crc = _calculateChecksum8(bytes, 0, bytes.length);
    return [...bytes, crc];
  }

  // ─── Helper Methods ───────────────────────────

  /// Parse 2 bytes sebagai signed int16 (little-endian)
  static int _toInt16(int lo, int hi) {
    final value = lo | (hi << 8);
    // Convert to signed 16-bit
    if (value > 32767) return value - 65536;
    return value;
  }

  /// Parse 2 bytes sebagai unsigned int16 (little-endian)
  static int _toUint16(int lo, int hi) {
    return lo | (hi << 8);
  }

  /// Hitung checksum XOR 8-bit
  static int _calculateChecksum8(List<int> data, int start, int end) {
    int crc = 0;
    for (int i = start; i < end; i++) {
      crc ^= data[i];
    }
    return crc & 0xFF;
  }

  /// Hitung checksum XOR 16-bit (2 bytes)
  static int _calculateChecksum16(List<int> data, int start, int end) {
    int crc = 0;
    for (int i = start; i < end; i++) {
      crc ^= data[i];
    }
    return crc & 0xFFFF;
  }

  /// Convert byte list ke hex string untuk debugging
  static String bytesToHex(List<int> bytes) {
    return bytes.map((b) => '0x${b.toRadixString(16).padLeft(2, '0')}').join(' ');
  }
}
