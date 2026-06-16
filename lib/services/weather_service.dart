import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class WeatherService {
  String get apiKey {
    final key = dotenv.env['WEATHER_API_KEY'] ?? '';
    return key;
  }
  
  final String baseUrl = 'https://api.weatherapi.com/v1/forecast.json';
  final String geoUrl = 'https://api.weatherapi.com/v1/search.json';

  Future<Map<String, dynamic>> fetchWeather(String cityName) async {
    if (apiKey.isEmpty) throw Exception('API Key is missing');
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?key=$apiKey&q=$cityName&days=7&aqi=yes&alerts=no'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'name': data['location']['name'],
          'region': data['location']['region'],
          'country': data['location']['country'],
          'localtime': data['location']['localtime'],
          'temp': data['current']['temp_c'],
          'temp_f': data['current']['temp_f'],
          'isDay': data['current']['is_day'] == 1,
          'condition': data['current']['condition']['text'],
          'high': data['forecast']['forecastday'][0]['day']['maxtemp_c'],
          'low': data['forecast']['forecastday'][0]['day']['mintemp_c'],
          'high_f': data['forecast']['forecastday'][0]['day']['maxtemp_f'],
          'low_f': data['forecast']['forecastday'][0]['day']['mintemp_f'],
          'feelsLike': data['current']['feelslike_c'],
          'feelsLike_f': data['current']['feelslike_f'],
          'humidity': data['current']['humidity'],
          'uv': data['current']['uv'],
          'windSpeed': data['current']['wind_kph'],
          'windSpeed_mph': data['current']['wind_mph'],
          'windDir': data['current']['wind_dir'],
          'windDegree': data['current']['wind_degree'],
          'pressure': data['current']['pressure_mb'],
          'pressure_in': data['current']['pressure_in'],
          'visibility': data['current']['vis_km'],
          'visibility_miles': data['current']['vis_miles'],
          'sunset': data['forecast']['forecastday'][0]['astro']['sunset'],
          'sunrise': data['forecast']['forecastday'][0]['astro']['sunrise'],
          'moonPhase': data['forecast']['forecastday'][0]['astro']['moon_phase'],
          'moonIllumination': data['forecast']['forecastday'][0]['astro']['moon_illumination'],
          'precip': data['current']['precip_mm'],
          'aqi': data['current']['air_quality']?['pm2_5'] ?? 0,
          'hourly': data['forecast']['forecastday'][0]['hour'],
          'daily': data['forecast']['forecastday'],
        };
      } else {
        final errorData = json.decode(response.body);
        String message = errorData['error']?['message'] ?? 'Failed to load weather data';
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchWeatherByLocation(double lat, double lon) async {
    return fetchWeather("$lat,$lon");
  }

  // High-Accuracy Web Geocoding (CORS-friendly)
  Future<Map<String, String>> getLocationNames(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lon&localityLanguage=en'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        return {
          'town': data['locality'] ?? data['city'] ?? "",
          'city': data['city'] ?? data['principalSubdivision'] ?? "",
          'state': data['principalSubdivision'] ?? "",
        };
      }
    } catch (e) {
      debugPrint("Web Geocoding failed: $e");
    }
    return {};
  }

  Future<List<dynamic>> getCitySuggestions(String query) async {
    if (query.length < 3) return [];
    try {
      final response = await http.get(Uri.parse('$geoUrl?key=$apiKey&q=$query'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => {
          'name': item['name'],
          'country': item['country'],
          'state': item['region'],
        }).toList();
      }
    } catch (e) {}
    return [];
  }
}
