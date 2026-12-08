
import 'package:shared_preferences/shared_preferences.dart';

class CityPreferencesService {
  static const String _lastCityKey = 'last_searched_city';
  static const String _recentCitiesKey = 'recent_searched_cities';

  static const int _maxRecentCities = 5;

  static Future<String?> getLastCity() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_lastCityKey);
  }

  static Future<void> saveLastCity(String city) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_lastCityKey, city);
  }

  static Future<List<String>> getRecentCities() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getStringList(_recentCitiesKey) ?? [];
  }

  static Future<void> saveRecentCity(String city) async {
    final preferences = await SharedPreferences.getInstance();

    final recentCities =
        preferences.getStringList(_recentCitiesKey) ?? [];

    recentCities.removeWhere(
      (item) => item.toLowerCase() == city.toLowerCase(),
    );

    recentCities.insert(0, city);

    if (recentCities.length > _maxRecentCities) {
      recentCities.removeRange(
        _maxRecentCities,
        recentCities.length,
      );
    }

    await preferences.setStringList(
      _recentCitiesKey,
      recentCities,
    );
  }
}
