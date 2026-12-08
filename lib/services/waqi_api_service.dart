
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality.dart';

class WaqiApiService {
  static Future<AirQuality> fetchByCity(String city) async {
    if (ApiConfig.waqiToken.isEmpty) {
      throw Exception(
        'WAQI API token tidak ditemukan. '
        'Jalankan aplikasi dengan --dart-define-from-file=env.json.',
      );
    }

    final encodedCity = Uri.encodeComponent(city);

    final url = Uri.parse(
      '${ApiConfig.waqiBaseUrl}/feed/$encodedCity/'
      '?token=${ApiConfig.waqiToken}',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'HTTP Error: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (responseData['status'] != 'ok') {
      throw Exception(
        'WAQI API Error: ${responseData['data']}',
      );
    }

    final data = responseData['data'] as Map<String, dynamic>;

    return AirQuality.fromJson(data);
  }
}
