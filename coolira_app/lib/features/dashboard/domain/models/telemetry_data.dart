/// Model data telemetri dari ESP32/sensor helm
class TelemetryData {
  final String helmetId;
  final double temperature; // °C
  final double humidity; // %
  final double? heatIndex; // °C (opsional)
  final DateTime recordedAt;

  const TelemetryData({
    required this.helmetId,
    required this.temperature,
    required this.humidity,
    this.heatIndex,
    required this.recordedAt,
  });

  /// Heat index dihitung jika tidak ada dari sensor
  /// Formula: Rothfusz regression (simplified)
  double get computedHeatIndex => heatIndex ?? _calculateHeatIndex();

  double _calculateHeatIndex() {
    final t = temperature;
    final rh = humidity;
    if (t < 27) return t; // Heat index tidak relevan < 27°C

    // Simplified heat index formula (NOAA)
    double hi = -8.785 +
        1.611 * t +
        2.339 * rh +
        -0.146 * t * rh +
        -0.013 * t * t +
        -0.016 * rh * rh +
        0.002 * t * t * rh +
        0.001 * t * rh * rh +
        -0.000004 * t * t * rh * rh;
    return double.parse(hi.toStringAsFixed(1));
  }

  factory TelemetryData.fromJson(Map<String, dynamic> json) {
    return TelemetryData(
      helmetId: json['helmetId'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      heatIndex: json['heatIndex'] != null
          ? (json['heatIndex'] as num).toDouble()
          : null,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}

/// Model status kipas dari ESP32
class FanStatusData {
  final String helmetId;
  final bool fanOn;
  final int fanSpeed; // 0-255 PWM
  final bool autoMode;
  final DateTime recordedAt;

  const FanStatusData({
    required this.helmetId,
    required this.fanOn,
    required this.fanSpeed,
    required this.autoMode,
    required this.recordedAt,
  });

  /// Persentase kecepatan kipas (0-100%)
  double get speedPercent => (fanSpeed / 255) * 100;

  /// Label kecepatan
  String get speedLabel => '${speedPercent.round()}%';

  factory FanStatusData.fromJson(Map<String, dynamic> json) {
    return FanStatusData(
      helmetId: json['helmetId'] as String,
      fanOn: json['fanOn'] as bool,
      fanSpeed: (json['fanSpeed'] as num).toInt(),
      autoMode: json['autoMode'] as bool,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}

/// Model data dashboard (gabungan telemetry + fan)
class DashboardData {
  final TelemetryData? telemetry;
  final FanStatusData? fanStatus;

  const DashboardData({this.telemetry, this.fanStatus});

  /// Data dummy untuk testing UI
  factory DashboardData.dummy() {
    return DashboardData(
      telemetry: TelemetryData(
        helmetId: 'HELM-001',
        temperature: 33.5,
        humidity: 72.0,
        recordedAt: DateTime.now(),
      ),
      fanStatus: FanStatusData(
        helmetId: 'HELM-001',
        fanOn: true,
        fanSpeed: 180,
        autoMode: true,
        recordedAt: DateTime.now(),
      ),
    );
  }
}
