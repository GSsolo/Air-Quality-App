import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality.dart';

class WaqiApiService {
  // Daftar stasiun alternatif untuk Makassar.
  static const List<String> _makassarStations = [
    'A503761', // Antang - Nafas
    'A416851', // Makassar Ujung Pandang
  ];

  static Future<AirQuality> fetchByCity(String city) async {
    if (ApiConfig.waqiToken.isEmpty) {
      throw Exception('WAQI API token tidak ditemukan.');
    }

    final normalizedCity = city.trim().toLowerCase();

    // Khusus Makassar, coba beberapa stasiun.
    if (normalizedCity == 'makassar') {
      AirQuality? fallbackData;

      for (final stationId in _makassarStations) {
        try {
          final result = await _fetchStation(stationId);

          // Prioritaskan stasiun yang memiliki nilai AQI.
          if (result.aqi != null) {
            return result;
          }

          // Simpan data jika AQI belum tersedia.
          fallbackData ??= result;
        } catch (_) {
          // Jika satu stasiun gagal, coba stasiun berikutnya.
          continue;
        }
      }

      // Jika semua stasiun tidak memiliki AQI,
      // kembalikan data terakhir yang berhasil diperoleh.
      if (fallbackData != null) {
        return fallbackData;
      }

      throw Exception('Data dari seluruh stasiun Makassar tidak tersedia.');
    }

    // Pencarian stasiun untuk kota lainnya.
    final searchUrl = Uri.parse(
      '${ApiConfig.waqiBaseUrl}/search/'
      '?keyword=${Uri.encodeQueryComponent(city)}'
      '&token=${ApiConfig.waqiToken}',
    );

    final searchResponse = await http.get(searchUrl);

    if (searchResponse.statusCode != 200) {
      throw Exception('Search HTTP Error: ${searchResponse.statusCode}');
    }

    final searchData = jsonDecode(searchResponse.body) as Map<String, dynamic>;

    if (searchData['status'] != 'ok') {
      throw Exception('WAQI Search Error: ${searchData['data']}');
    }

    final stations = searchData['data'] as List<dynamic>;

    if (stations.isEmpty) {
      throw Exception('No monitoring station found for "$city".');
    }

    final firstStation = stations.first as Map<String, dynamic>;

    final stationId = firstStation['uid'];

    if (stationId == null) {
      throw Exception('Station ID tidak ditemukan.');
    }

    return _fetchStation('@$stationId');
  }

  // Mengambil data dari satu stasiun WAQI.
  static Future<AirQuality> _fetchStation(String stationId) async {
    final feedUrl = Uri.parse(
      '${ApiConfig.waqiBaseUrl}/feed/$stationId/'
      '?token=${ApiConfig.waqiToken}',
    );

    final response = await http.get(feedUrl);

    if (response.statusCode != 200) {
      throw Exception('Feed HTTP Error: ${response.statusCode}');
    }

    final feedData = jsonDecode(response.body) as Map<String, dynamic>;

    if (feedData['status'] != 'ok') {
      throw Exception('WAQI Feed Error: ${feedData['data']}');
    }

    final data = feedData['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Format data WAQI tidak valid.');
    }

    return AirQuality.fromJson(data);
  }
}
