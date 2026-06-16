import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsService? _settingsService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _settingsService = SettingsService(prefs);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B10),
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionTitle("Units"),
                _buildSettingTile(
                  title: "Temperature",
                  subtitle: "Display temperature in ${_settingsService!.tempUnit == 'C' ? 'Celsius' : 'Fahrenheit'}",
                  value: _settingsService!.tempUnit,
                  options: ['C', 'F'],
                  onChanged: (val) async {
                    await _settingsService!.setTempUnit(val!);
                    setState(() {});
                  },
                ),
                _buildSettingTile(
                  title: "Wind Speed",
                  subtitle: "Display wind speed in ${_settingsService!.windUnit}",
                  value: _settingsService!.windUnit,
                  options: ['kph', 'mph'],
                  onChanged: (val) async {
                    await _settingsService!.setWindUnit(val!);
                    setState(() {});
                  },
                ),
                _buildSettingTile(
                  title: "Pressure",
                  subtitle: "Display pressure in ${_settingsService!.pressureUnit}",
                  value: _settingsService!.pressureUnit,
                  options: ['mb', 'in'],
                  onChanged: (val) async {
                    await _settingsService!.setPressureUnit(val!);
                    setState(() {});
                  },
                ),
                _buildSettingTile(
                  title: "Visibility",
                  subtitle: "Display visibility in ${_settingsService!.visibilityUnit}",
                  value: _settingsService!.visibilityUnit,
                  options: ['km', 'miles'],
                  onChanged: (val) async {
                    await _settingsService!.setVisibilityUnit(val!);
                    setState(() {});
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        trailing: DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF1A1C24),
          underline: const SizedBox(),
          items: options.map((opt) {
            return DropdownMenuItem(
              value: opt,
              child: Text(opt, style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
