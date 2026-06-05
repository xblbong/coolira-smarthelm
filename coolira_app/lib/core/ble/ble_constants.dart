/// Coolira BLE Constants
///
/// UUID dan konfigurasi untuk komunikasi BLE dengan ESP32 helm.
/// UUID harus cocok dengan yang di-program di ESP32 firmware.
abstract final class BleConstants {
  // ─── Service UUID ─────────────────────────────
  /// Coolira BLE Service UUID
  /// ESP32 mendaftarkan service ini saat advertising
  static const String serviceUuid = '12345678-1234-5678-1234-56789abcdef0';

  // ─── Characteristic UUIDs ─────────────────────
  /// Telemetry: suhu, kelembapan, heat index, battery
  /// Properties: Read, Notify
  static const String telemetryCharUuid =
      '12345678-1234-5678-1234-56789abcdef1';

  /// Fan Status: mode, speed, auto
  /// Properties: Read, Write, Notify
  static const String fanStatusCharUuid =
      '12345678-1234-5678-1234-56789abcdef2';

  // ─── Device Name ──────────────────────────────
  /// Prefix nama device saat advertising
  static const String deviceNamePrefix = 'COOLIRA';

  // ─── Timeouts ─────────────────────────────────
  static const Duration scanTimeout = Duration(seconds: 10);
  static const Duration connectionTimeout = Duration(seconds: 15);

  // ─── Packet Headers ───────────────────────────
  static const int telemetryHeader = 0x01;
  static const int fanStatusHeader = 0x02;

  // ─── Packet Sizes ─────────────────────────────
  static const int telemetryPacketSize = 11;
  static const int fanStatusPacketSize = 5;
}
