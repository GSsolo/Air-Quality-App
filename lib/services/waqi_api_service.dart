
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality.dart';

class WaqiApiService {
  static const Duration _timeoutDuration = Duration(seconds: 15);

  static const List<String> _makassarStations = [
    'A503761',
    'A416851',
  ];

  static Future<AirQuality> fetchByCity(String city) async {
    if (ApiConfig.waqiToken.isEmpty) {
      throw Exception(
        'API token belum dikonfigurasi. Periksa file env.json.',
      );
    }

    final normalizedCity = city.trim().toLowerCase();

    if (normalizedCity.isEmpty) {
      throw Exception('Nama kota tidak boleh kosong.');
    }

    try {
      if (normalizedCity == 'makassar') {
        return await _fetchMakassar();
      }

      final searchUrl = Uri.parse(
        '${ApiConfig.waqiBaseUrl}/search/'
        '?keyword=${Uri.encodeQueryComponent(city.trim())}'
        '&token=${ApiConfig.waqiToken}',
      );

      final searchResponse = await http
          .get(searchUrl)
          .timeout(_timeoutDuration);

      if (searchResponse.statusCode != 200) {
        throw Exception(
          'Server pencarian sedang bermasalah. '
          'HTTP ${searchResponse.statusCode}.',
        );
      }

      final searchData = _decodeResponse(searchResponse.body);

      if (searchData['status'] != 'ok') {
        throw Exception(
          'Pencarian kota gagal. ${searchData['data']}',
        );
      }

      final stations = searchData['data'];

      if (stations is! List || stations.isEmpty) {
        throw Exception(
          'Stasiun pemantauan untuk "$city" tidak ditemukan.',
        );
      }

      final firstStation = stations.first;

      if (firstStation is! Map) {
        throw Exception('Data stasiun tidak valid.');
      }

      final stationId = firstStation['uid'];

      if (stationId == null) {
        throw Exception('ID stasiun tidak ditemukan.');
      }

      return await _fetchStation('@$stationId');
    } on TimeoutException {
      throw Exception(
        'Koneksi terlalu lama. Periksa internet dan coba lagi.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } on FormatException {
      throw Exception(
        'Format data dari server tidak valid.',
      );
    }
  }

  static Future<AirQuality> _fetchMakassar() async {
    AirQuality? fallbackData;

    for (final stationId in _makassarStations) {
      try {
        final result = await _fetchStation(stationId);

        if (result.aqi != null) {
          return result;
        }

        fallbackData ??= result;
      } on Exception {
        continue;
      }
    }

    if (fallbackData != null) {
      return fallbackData;
    }

    throw Exception(
      'Data dari seluruh stasiun Makassar tidak tersedia.',
    );
  }

  static Future<AirQuality> _fetchStation(
    String stationId,
  ) async {
    final feedUrl = Uri.parse(
      '${ApiConfig.waqiBaseUrl}/feed/$stationId/'
      '?token=${ApiConfig.waqiToken}',
    );

    final response = await http
        .get(feedUrl)
        .timeout(_timeoutDuration);

    if (response.statusCode != 200) {
      throw Exception(
        'Server data kualitas udara bermasalah. '
        'HTTP ${response.statusCode}.',
      );
    }

    final feedData = _decodeResponse(response.body);

    if (feedData['status'] != 'ok') {
      throw Exception(
        'Data kualitas udara gagal diperoleh: ${feedData['data']}',
      );
    }

    final data = feedData['data'];

    if (data is! Map) {
      throw Exception('Data kualitas udara tidak valid.');
    }

    return AirQuality.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  static Map<String, dynamic> _decodeResponse(String body) {
    final decoded = jsonDecode(body);

    if (decoded is! Map) {
      throw const FormatException(
        'Respons server bukan JSON object.',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }
}
