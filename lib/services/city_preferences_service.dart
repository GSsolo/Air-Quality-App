
import 'package:shared_preferences/shared_preferences.dart';

class CityPreferencesService {
  static const String _lastCityKey = 'last_searched_city';

  static Future<String?> getLastCity() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString(_lastCityKey);
  }

  static Future<void> saveLastCity(String city) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_lastCityKey, city);
  }
}
