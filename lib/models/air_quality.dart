
class AirQuality {
  final String city;
  final int aqi;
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

  // Convert JSON data into an AirQuality object
  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final iaqi = json['iaqi'] ?? {};
    final cityData = json['city'] ?? {};
    final timeData = json['time'] ?? {};

    return AirQuality(
      city: cityData['name'] ?? 'Unknown location',
      aqi: (json['aqi'] as num?)?.toInt() ?? 0,
      dominantPollutant: json['dominentpol'] ?? 'Unknown',
      pm25: (iaqi['pm25']?['v'] as num?)?.toDouble(),
      pm10: (iaqi['pm10']?['v'] as num?)?.toDouble(),
      no2: (iaqi['no2']?['v'] as num?)?.toDouble(),
      o3: (iaqi['o3']?['v'] as num?)?.toDouble(),
      updateTime: timeData['s'],
    );
  }

  // Determine AQI category
  String get aqiCategory {
    if (aqi <= 50) {
      return 'Good';
    } else if (aqi <= 100) {
      return 'Moderate';
    } else if (aqi <= 150) {
      return 'Unhealthy for Sensitive Groups';
    } else if (aqi <= 200) {
      return 'Unhealthy';
    } else if (aqi <= 300) {
      return 'Very Unhealthy';
    } else {
      return 'Hazardous';
    }
  }
}
