
import '../config/api_config.dart';

class WaqiApiService {
  static Uri getCityFeedUri(String city) {
    final encodedCity = Uri.encodeComponent(city);

    return Uri.parse(
      '${ApiConfig.waqiBaseUrl}/feed/$encodedCity/'
      '?token=${ApiConfig.waqiToken}',
    );
  }
}
