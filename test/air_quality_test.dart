
import 'package:flutter_test/flutter_test.dart';
import 'package:air_quality_app/models/air_quality.dart';

void main() {
  group('AirQuality Model Tests', () {
    test('should parse air quality data correctly', () {
      final json = {
        'aqi': 45,
        'dominentpol': 'pm25',
        'city': {
          'name': 'Jakarta',
        },
        'time': {
          's': '2026-12-08 10:00:00',
        },
        'iaqi': {
          'pm25': {'v': 12.5},
          'pm10': {'v': 20.0},
          'no2': {'v': 5.0},
          'o3': {'v': 30.0},
        },
      };

      final result = AirQuality.fromJson(json);

      expect(result.city, 'Jakarta');
      expect(result.aqi, 45);
      expect(result.dominantPollutant, 'pm25');
      expect(result.pm25, 12.5);
      expect(result.pm10, 20.0);
      expect(result.no2, 5.0);
      expect(result.o3, 30.0);
    });

    test('should return Good for AQI 45', () {
      final result = AirQuality(
        city: 'Jakarta',
        aqi: 45,
        dominantPollutant: 'pm25',
      );

      expect(result.aqiCategory, 'Good');
    });

    test('should return Moderate for AQI 75', () {
      final result = AirQuality(
        city: 'Jakarta',
        aqi: 75,
        dominantPollutant: 'pm25',
      );

      expect(result.aqiCategory, 'Moderate');
    });

    test('should return Unhealthy for AQI 175', () {
      final result = AirQuality(
        city: 'Jakarta',
        aqi: 175,
        dominantPollutant: 'pm25',
      );

      expect(result.aqiCategory, 'Unhealthy');
    });

    test('should return Data unavailable when AQI is null', () {
      final result = AirQuality(
        city: 'Jakarta',
        aqi: null,
        dominantPollutant: 'Unknown',
      );

      expect(result.aqiCategory, 'Data unavailable');
    });
  });
}
