
class AirQuality {
  final String city;
  final int? aqi;
  final String dominantPollutant;
  final double? pm25;
  final double? pm10;
  final double? no2;
  final double? o3;
  final String? updateTime;

  AirQuality({
    required this.city,
    required this.aqi,
    required this.dominantPollutant,
    this.pm25,
    this.pm10,
    this.no2,
    this.o3,
    this.updateTime,
  });

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static double? _getPollutant(
    Map<String, dynamic> iaqi,
    String pollutant,
  ) {
    final pollutantData = iaqi[pollutant];

    if (pollutantData is! Map) return null;

    return _toDouble(pollutantData['v']);
  }

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final iaqi = json['iaqi'] is Map
        ? Map<String, dynamic>.from(json['iaqi'])
        : <String, dynamic>{};

    final cityData = json['city'] is Map
        ? Map<String, dynamic>.from(json['city'])
        : <String, dynamic>{};

    final timeData = json['time'] is Map
        ? Map<String, dynamic>.from(json['time'])
        : <String, dynamic>{};

    final rawAqi = json['aqi'];

    final int? parsedAqi = rawAqi is num
        ? rawAqi.toInt()
        : int.tryParse(rawAqi?.toString() ?? '');

    return AirQuality(
      city: cityData['name']?.toString() ?? 'Unknown location',
      aqi: parsedAqi,
      dominantPollutant:
          json['dominentpol']?.toString() ?? 'Unknown',
      pm25: _getPollutant(iaqi, 'pm25'),
      pm10: _getPollutant(iaqi, 'pm10'),
      no2: _getPollutant(iaqi, 'no2'),
      o3: _getPollutant(iaqi, 'o3'),
      updateTime: timeData['s']?.toString(),
    );
  }

  String get aqiCategory {
    if (aqi == null) return 'Data unavailable';
    if (aqi! <= 50) return 'Good';
    if (aqi! <= 100) return 'Moderate';
    if (aqi! <= 150) {
      return 'Unhealthy for Sensitive Groups';
    }
    if (aqi! <= 200) return 'Unhealthy';
    if (aqi! <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }
}
