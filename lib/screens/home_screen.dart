
import 'package:material_ui/material_ui.dart';

import '../models/air_quality.dart';
import '../services/waqi_api_service.dart';
import '../services/city_preferences_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController =
      TextEditingController();

  static const Color primaryColor = Color(0xFF168B79);
  static const Color backgroundColor = Color(0xFFF5F8FA);

  AirQuality? _airQuality;
  bool _isLoading = false;
  String? _errorMessage;
  String _currentCity = 'Jakarta';

  List<String> _recentCities = [];

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  // Membaca kota terakhir dan riwayat pencarian.
  Future<void> _initializeApp() async {
    String initialCity = 'Jakarta';
    List<String> savedRecentCities = [];

    try {
      final savedCity =
          await CityPreferencesService.getLastCity();

      savedRecentCities =
          await CityPreferencesService.getRecentCities();

      if (savedCity != null && savedCity.trim().isNotEmpty) {
        initialCity = savedCity.trim();
      }
    } catch (_) {
      // Gunakan Jakarta jika penyimpanan gagal dibaca.
    }

    if (!mounted) return;

    setState(() {
      _currentCity = initialCity;
      _recentCities = savedRecentCities;
    });

    await _loadCity(initialCity);
  }

  // Mengambil data kualitas udara berdasarkan kota.
  Future<void> _loadCity(String city) async {
    if (_isLoading) return;

    final normalizedCity = city.trim();

    if (normalizedCity.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _airQuality = null;
      _currentCity = normalizedCity;
    });

    try {
      final result =
          await WaqiApiService.fetchByCity(normalizedCity);

      if (!mounted) return;

      setState(() {
        _airQuality = result;
        _isLoading = false;
      });

      // Simpan kota hanya setelah data berhasil diperoleh.
      try {
        await CityPreferencesService.saveLastCity(
          normalizedCity,
        );

        await CityPreferencesService.saveRecentCity(
          normalizedCity,
        );

        final recentCities =
            await CityPreferencesService.getRecentCities();

        if (!mounted) return;

        setState(() {
          _recentCities = recentCities;
        });
      } catch (_) {
        // Kegagalan penyimpanan tidak membatalkan data AQI.
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _airQuality = null;
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  // Mencari kota melalui kolom pencarian.
  void _searchCity() {
    if (_isLoading) return;

    final city = _cityController.text.trim();

    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a city name.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    _loadCity(city);
  }

  // Memilih kota dari riwayat pencarian.
  void _selectRecentCity(String city) {
    if (_isLoading) return;

    _cityController.text = city;
    FocusScope.of(context).unfocus();

    _loadCity(city);
  }

  // Tampilan riwayat pencarian.
  Widget _buildRecentSearches() {
    if (_recentCities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Searches',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24333D),
              ),
            ),
            Text(
              '${_recentCities.length} cities',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _recentCities.map((city) {
            return ActionChip(
              avatar: const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: primaryColor,
              ),
              label: Text(city),
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xFFE8EEF0),
              ),
              onPressed: _isLoading
                  ? null
                  : () => _selectRecentCity(city),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getAqiColor(int aqi) {
    if (aqi <= 50) return const Color(0xFF168B79);
    if (aqi <= 100) return const Color(0xFFE5A000);
    if (aqi <= 150) return const Color(0xFFE87535);
    if (aqi <= 200) return const Color(0xFFD94343);
    if (aqi <= 300) return const Color(0xFF8A4BAF);
    return const Color(0xFF7A2935);
  }

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF24333D),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildPollutantCard(
    String name,
    double? value,
    String unit,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE8EEF0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5F2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF34454E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value?.toStringAsFixed(1) ?? '--',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24333D),
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAqiCard() {
    if (_isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF168B79),
              Color(0xFF36AD91),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          children: [
            CircularProgressIndicator(
              color: Colors.white,
            ),
            SizedBox(height: 18),
            Text(
              'Fetching air quality data...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null || _airQuality == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFE8EEF0),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load air quality data',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24333D),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () => _loadCity(_currentCity),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    final airQuality = _airQuality!;

    final aqiColor = airQuality.aqi != null
        ? _getAqiColor(airQuality.aqi!)
        : Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF168B79),
            Color(0xFF36AD91),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      airQuality.city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Air quality monitoring data',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 25,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                Text(
                  airQuality.aqi?.toString() ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'US AQI',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(
                      Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 9,
                    ),
                    child: Text(
                      airQuality.aqiCategory,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: aqiColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Dominant pollutant: ${airQuality.dominantPollutant.toUpperCase()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (airQuality.updateTime != null) ...[
            const SizedBox(height: 12),
            Text(
              'Last updated: ${airQuality.updateTime}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Text(
          'Air Quality',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF24333D),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFE2F2EE),
              child: Icon(
                Icons.air,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Breathe better,',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: Color(0xFF24333D),
              ),
            ),
            const Text(
              'live healthier.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check the air quality in your city today.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),

            // City search
            TextField(
              controller: _cityController,
              enabled: !_isLoading,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchCity(),
              decoration: InputDecoration(
                hintText: 'Search city...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: primaryColor,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 17,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EEF0),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: primaryColor,
                    width: 1.5,
                  ),
                ),
                suffixIcon: IconButton(
                  onPressed: _isLoading ? null : _searchCity,
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    color: primaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Recent search history
            _buildRecentSearches(),

            if (_recentCities.isNotEmpty)
              const SizedBox(height: 12),

            // Loading progress bar
            if (_isLoading) ...[
              const SizedBox(height: 12),
              const ClipRRect(
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: Color(0xFFE2EFEC),
                  color: primaryColor,
                ),
              ),
            ],

            const SizedBox(height: 30),

            // AQI overview
            _buildSectionTitle(
              'Air Quality Overview',
              'Current air quality information',
            ),
            const SizedBox(height: 16),
            _buildAqiCard(),

            const SizedBox(height: 30),

            // Pollutant details
            _buildSectionTitle(
              'Pollutant Details',
              'Air pollutant concentration',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildPollutantCard(
                  'PM2.5',
                  _airQuality?.pm25,
                  'µg/m³',
                  Icons.blur_on,
                ),
                const SizedBox(width: 12),
                _buildPollutantCard(
                  'PM10',
                  _airQuality?.pm10,
                  'µg/m³',
                  Icons.grain,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildPollutantCard(
                  'NO2',
                  _airQuality?.no2,
                  'µg/m³',
                  Icons.cloud,
                ),
                const SizedBox(width: 12),
                _buildPollutantCard(
                  'O3',
                  _airQuality?.o3,
                  'µg/m³',
                  Icons.wb_sunny,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Data provided by World Air Quality Index (WAQI).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
