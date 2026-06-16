import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _tempUnitKey = 'temp_unit'; // 'C' or 'F'
  static const String _windUnitKey = 'wind_unit'; // 'kph' or 'mph'
  static const String _pressureUnitKey = 'pressure_unit'; // 'mb' or 'in'
  static const String _visibilityUnitKey = 'visibility_unit'; // 'km' or 'miles'
  static const String _lastWeatherKey = 'last_weather_data';

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  String get tempUnit => _prefs.getString(_tempUnitKey) ?? 'C';
  String get windUnit => _prefs.getString(_windUnitKey) ?? 'kph';
  String get pressureUnit => _prefs.getString(_pressureUnitKey) ?? 'mb';
  String get visibilityUnit => _prefs.getString(_visibilityUnitKey) ?? 'km';

  String? get lastWeatherData => _prefs.getString(_lastWeatherKey);
  Future<void> setLastWeatherData(String json) => _prefs.setString(_lastWeatherKey, json);

  Future<void> setTempUnit(String value) => _prefs.setString(_tempUnitKey, value);
  Future<void> setWindUnit(String value) => _prefs.setString(_windUnitKey, value);
  Future<void> setPressureUnit(String value) => _prefs.setString(_pressureUnitKey, value);
  Future<void> setVisibilityUnit(String value) => _prefs.setString(_visibilityUnitKey, value);
}
