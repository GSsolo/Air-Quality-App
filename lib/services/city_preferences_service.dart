
import 'package:shared_preferences/shared_preferences.dart';

class CityPreferencesService {
  static const String _lastCityKey = 'last_searched_city';
  static const String _recentCitiesKey = 'recent_searched_cities';

  // Mengambil kota terakhir yang dibuka.
  static Future<String?> getLastCity() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_lastCityKey);
  }

  // Menyimpan kota terakhir yang berhasil dibuka.
  static Future<void> saveLastCity(String city) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_lastCityKey, city);
  }

  // Mengambil daftar riwayat pencarian.
  static Future<List<String>> getRecentCities() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_recentCitiesKey) ?? [];
  }

  // Menyimpan kota baru ke riwayat.
  static Future<void> saveRecentCity(String city) async {
    final preferences = await SharedPreferences.getInstance();
    final recentCities =
        preferences.getStringList(_recentCitiesKey) ?? [];

    // Hapus kota yang sama agar tidak ada duplikasi.
    recentCities.removeWhere(
      (item) => item.toLowerCase() == city.toLowerCase(),
    );

    // Kota terbaru diletakkan di urutan pertama.
    recentCities.insert(0, city);

    await preferences.setStringList(
      _recentCitiesKey,
      recentCities,
    );
  }
}
