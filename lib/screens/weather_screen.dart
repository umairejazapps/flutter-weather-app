import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:location/location.dart' as loc;
import 'package:geocoding/geocoding.dart';
import '../widgets/background_animations.dart';
import '../widgets/forecast_widgets.dart';
import '../widgets/detail_widgets.dart';
import '../services/weather_service.dart';
import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';
import 'settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final WeatherService _weatherService = WeatherService();
  final loc.Location _location = loc.Location();
  
  Map<String, dynamic>? _weatherData;
  String _town = "Detecting...";
  String _city = "";
  String _state = "";
  
  String _weatherCondition = "Sunny"; 
  bool _isDay = true;
  bool _isLoading = false;
  bool _isSearching = false;
  List<dynamic> _suggestions = [];
  double _bgOpacity = 1.0;
  SettingsService? _settingsService;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _initializeLocation();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _settingsService = SettingsService(prefs);
      
      // Load cached weather data instantly
      final cachedData = _settingsService!.lastWeatherData;
      if (cachedData != null) {
        try {
          final data = json.decode(cachedData);
          _weatherData = data;
          _town = data['name'] ?? "Detecting...";
          _city = data['region'] ?? "";
          _state = data['country'] ?? "";
          _isDay = data['isDay'] ?? true;
          _updateWeatherCondition(data['condition'] ?? "Sunny");
        } catch (e) {
          debugPrint("Error loading cached weather: $e");
        }
      }
    });
  }

  void _onScroll() {
    double offset = _scrollController.offset;
    double newOpacity = 1.0 - (offset / 300).clamp(0.0, 0.7);
    if (newOpacity != _bgOpacity) {
      setState(() {
        _bgOpacity = newOpacity;
      });
    }
  }

  Future<void> _initializeLocation() async {
    // Only show loading if we don't have cached data to show
    if (mounted && _weatherData == null) {
      setState(() => _isLoading = true);
    }
    
    try {
      // 1. Check Permissions and Service
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) { _performSearch("London"); return; }
      }

      loc.PermissionStatus permission = await _location.hasPermission();
      if (permission == loc.PermissionStatus.denied) {
        permission = await _location.requestPermission();
        if (permission != loc.PermissionStatus.granted) { _performSearch("London"); return; }
      }

      // Try to enable background mode for faster future loads and notifications (Mobile only)
      if (!kIsWeb) {
        try {
          bool backgroundEnabled = await _location.isBackgroundModeEnabled();
          if (!backgroundEnabled) {
            await _location.enableBackgroundMode(enable: true);
          }
        } catch (e) {
          debugPrint("Background mode setup failed: $e");
        }
      }

      // 2. Set accuracy and get Location
      await _location.changeSettings(accuracy: loc.LocationAccuracy.balanced);
      
      // Use a more realistic timeout for GPS locks
      final locationData = await _location.getLocation().timeout(
        const Duration(seconds: 25),
        onTimeout: () => throw TimeoutException("Location request timed out"),
      );
      
      final double lat = locationData.latitude!;
      final double lon = locationData.longitude!;

      // 3. Fetch Weather FIRST (Priority)
      final data = await _weatherService.fetchWeatherByLocation(lat, lon);

      if (mounted) {
        setState(() {
          _weatherData = data;
          _town = data['name'];
          _city = data['region'] ?? "";
          _state = data['country'] ?? "";
          _isLoading = false;
          _isDay = data['isDay'] ?? true;
          _updateWeatherCondition(data['condition']);
        });

        // Cache the successful data
        if (_settingsService != null) {
          _settingsService!.setLastWeatherData(json.encode(data));
        }
      }

      // 4. Fetch High-Accuracy Names in background (Non-blocking)
      _weatherService.getLocationNames(lat, lon).then((names) {
        if (mounted && names.isNotEmpty) {
          setState(() {
            _town = names['town'] ?? _town;
            _city = names['city'] ?? _city;
            _state = names['state'] ?? _state;
            
            if (_town == _city) _city = data['region'] ?? "";
            if (_city == _state) _state = data['country'] ?? "";
          });
        }
      }).catchError((e) => debugPrint("Background geocoding failed: $e"));
      return;

    } catch (e) {
      debugPrint("Location initialization failed: $e");
      if (_weatherData == null) {
        _performSearch("London");
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Sync failed. Showing last known weather."),
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  Future<void> _performSearch(String query) async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final data = await _weatherService.fetchWeather(query);
      if (mounted) {
        setState(() {
          _weatherData = data;
          _town = data['name'];
          _city = data['region'] ?? "";
          _state = data['country'] ?? "";
          _isLoading = false;
          _isDay = data['isDay'] ?? true;
          _updateWeatherCondition(data['condition']);
        });
        
        // Cache the successful data
        if (_settingsService != null) {
          _settingsService!.setLastWeatherData(json.encode(data));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  void _updateWeatherCondition(String condition) {
    String cond = condition.toLowerCase();
    if (cond.contains("thunder")) {
      _weatherCondition = "Thunder";
    } else if (cond.contains("rain") || 
               cond.contains("drizzle") || 
               cond.contains("shower") ||
               cond.contains("precip")) {
      _weatherCondition = "Rainy";
    } else if (cond.contains("sunny") || cond.contains("clear")) {
      _weatherCondition = "Sunny";
    } else if (cond.contains("cloud") || 
               cond.contains("overcast") || 
               cond.contains("mist") || 
               cond.contains("fog") ||
               cond.contains("haze")) {
      _weatherCondition = "Cloudy";
    } else {
      _weatherCondition = "Cloudy"; // Default
    }
  }

  Future<void> _fetchSuggestions(String query) async {
    if (query.length < 3) {
      setState(() { _suggestions = []; _isSearching = false; });
      return;
    }
    setState(() => _isSearching = true);
    try {
      final suggestions = await _weatherService.getCitySuggestions(query);
      if (mounted) setState(() { _suggestions = suggestions; _isSearching = false; });
    } catch (e) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B10),
      body: Stack(
        children: [
          RepaintBoundary(
            child: Opacity(
              opacity: _bgOpacity,
              child: BackgroundAnimations(
                key: ValueKey("$_town-$_weatherCondition-$_isDay"),
                weatherCondition: _weatherCondition, 
                isDay: _isDay
              ),
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () => _initializeLocation(),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      _buildHeader(),
                      const SizedBox(height: 10),
                      _buildSearchBar(),
                      if (_isLoading)
                        const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator(color: Colors.white))),
                      const SizedBox(height: 30),
                      _buildCurrentWeather(),
                      _buildRainAlert(),
                      const SizedBox(height: 30),
                      HourlyForecast(hourlyData: _weatherData?['hourly']),
                      const SizedBox(height: 20),
                      TenDayForecast(dailyData: _weatherData?['daily'], isCelsius: _settingsService?.tempUnit == 'C'),
                      const SizedBox(height: 20),
                      WeatherDetailGrid(weatherData: _weatherData, settings: _settingsService),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Mousam",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white70),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
            _loadSettings(); // Refresh units after returning
          },
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white10),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search City...",
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.white38),
              suffixIcon: _isSearching 
                ? const Padding(padding: EdgeInsets.all(12.0), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)))
                : (_searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, color: Colors.white70), onPressed: () { _searchController.clear(); setState(() => _suggestions = []); }) : null),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
            onChanged: _fetchSuggestions,
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                _performSearch(value);
                _searchController.clear();
                setState(() => _suggestions = []);
              }
            },
          ),
        ),
        if (_suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey[900]?.withOpacity(0.95),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _suggestions.map((city) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on, color: Colors.white70, size: 18),
                    title: Text("${city['name']}, ${city['country']}", style: const TextStyle(color: Colors.white)),
                    onTap: () {
                      _performSearch(city['name']);
                      _searchController.clear();
                      setState(() => _suggestions = []);
                    },
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentWeather() {
    if (_weatherData == null || _settingsService == null) {
      return Center(
        child: Column(
          children: const [
            Icon(Icons.wb_cloudy_outlined, size: 64, color: Colors.white10),
            SizedBox(height: 16),
            Text("Initializing Weather...", style: TextStyle(color: Colors.white38)),
          ],
        ),
      );
    }

    final bool isCelsius = _settingsService!.tempUnit == 'C';
    final temp = isCelsius ? _weatherData!['temp'] : _weatherData!['temp_f'];
    final high = isCelsius ? _weatherData!['high'] : _weatherData!['high_f'];
    final low = isCelsius ? _weatherData!['low'] : _weatherData!['low_f'];

    return Center(
      child: Column(
        children: [
          // 1. TOWN (BIG)
          Text(_town, textAlign: TextAlign.center, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.white)),
          
          // 2. Local Time
          if (_weatherData!['localtime'] != null)
            Text(
              _weatherData!['localtime'].toString().split(' ')[1],
              style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7), fontWeight: FontWeight.w300),
            ),

          // 3. CITY (MEDIUM)
          if (_city.isNotEmpty && _city != _town)
            Text(_city, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w400, color: Colors.white)),
          
          // 3. STATE (SMALL)
          if (_state.isNotEmpty)
            Text(_state, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.5))),
          
          const SizedBox(height: 12),
          Text("${temp.round()}°", style: const TextStyle(fontSize: 90, fontWeight: FontWeight.w200, color: Colors.white)),
          Text(_weatherData!['condition'].toUpperCase(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white70, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          Text("H:${high.round()}°  L:${low.round()}°", style: const TextStyle(fontSize: 18, color: Colors.white60)),
        ],
      ),
    );
  }

  Widget _buildRainAlert() {
    if (_weatherData == null || _weatherData!['hourly'] == null) return const SizedBox();
    
    final List<dynamic> hourly = _weatherData!['hourly'];
    final currentHour = DateTime.now().hour;
    
    // Check next 12 hours for rain
    Map<String, dynamic>? rainHour;
    for (int i = currentHour; i < currentHour + 12 && i < hourly.length; i++) {
      if (hourly[i]['chance_of_rain'] > 30) {
        rainHour = hourly[i];
        break;
      }
    }

    if (rainHour == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.umbrella, color: Colors.blueAccent),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Rain expected at ${rainHour['time'].toString().split(' ')[1]}",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  "There is a ${rainHour['chance_of_rain']}% chance of rain.",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
