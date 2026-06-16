import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:async';

import '../services/settings_service.dart';

class WeatherDetailGrid extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final SettingsService? settings;
  const WeatherDetailGrid({super.key, this.weatherData, this.settings});

  @override
  Widget build(BuildContext context) {
    if (weatherData == null || settings == null) return const SizedBox();

    final bool isCelsius = settings!.tempUnit == 'C';
    final bool isKph = settings!.windUnit == 'kph';
    final bool isMb = settings!.pressureUnit == 'mb';
    final bool isKm = settings!.visibilityUnit == 'km';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: GlassBox(
                    child: InfoBoxContent(
                        title: "FEELS LIKE",
                        value: isCelsius 
                            ? "${weatherData!['feelsLike'].round()}°"
                            : "${weatherData!['feelsLike_f'].round()}°",
                        subtitle: "Similar to the actual temperature."))),
            const SizedBox(width: 16),
            Expanded(child: GlassBox(child: UVIndexBox(uv: weatherData!['uv']))),
          ],
        ),
        const SizedBox(height: 16),
        GlassBox(
          child: WindBox(
            speed: isKph ? weatherData!['windSpeed'] : weatherData!['windSpeed_mph'],
            unit: settings!.windUnit,
            dir: weatherData!['windDir'],
            degree: weatherData!['windDegree'],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GlassBox(
                child: AnalogClockBox(localtime: weatherData!['localtime']),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
                child: GlassBox(
                    child: InfoBoxContent(
                        title: "SUNSET",
                        value: weatherData!['sunset'],
                        subtitle: "Sunrise: ${weatherData!['sunrise']}"))),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: GlassBox(
                    child: InfoBoxContent(
                        title: "VISIBILITY",
                        value: isKm 
                            ? "${weatherData!['visibility']} km"
                            : "${weatherData!['visibility_miles']} miles",
                        subtitle: isKm ? "It's perfectly clear." : "Visibility in miles."))),
            const SizedBox(width: 16),
            Expanded(
                child: GlassBox(
                    child: InfoBoxContent(
                        title: "HUMIDITY",
                        value: "${weatherData!['humidity']}%",
                        subtitle: "The dew point is high."))),
          ],
        ),
        const SizedBox(height: 16),
        GlassBox(
            child: MoonPhaseBox(
                phase: weatherData!['moonPhase'],
                illum: weatherData!['moonIllumination'])),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: GlassBox(child: AQIBox(aqi: weatherData!['aqi']))),
            const SizedBox(width: 16),
            Expanded(
                child: GlassBox(
                    child: InfoBoxContent(
                        title: "PRESSURE",
                        value: isMb 
                            ? "${weatherData!['pressure']} mb"
                            : "${weatherData!['pressure_in']} in",
                        subtitle: isMb ? "Atmospheric pressure." : "Pressure in inches."))),
          ],
        ),
      ],
    );
  }
}

class AQIBox extends StatelessWidget {
  final dynamic aqi;
  const AQIBox({super.key, this.aqi});

  int _calculateUS_AQI(double pm25) {
    if (pm25 <= 12.0) return _linearInterpolation(pm25, 0, 12, 0, 50);
    if (pm25 <= 35.4) return _linearInterpolation(pm25, 12.1, 35.4, 51, 100);
    if (pm25 <= 55.4) return _linearInterpolation(pm25, 35.5, 55.4, 101, 150);
    if (pm25 <= 150.4) return _linearInterpolation(pm25, 55.5, 150.4, 151, 200);
    if (pm25 <= 250.4) return _linearInterpolation(pm25, 150.5, 250.4, 201, 300);
    if (pm25 <= 350.4) return _linearInterpolation(pm25, 250.5, 350.4, 301, 400);
    return _linearInterpolation(pm25, 350.5, 500.4, 401, 500);
  }

  int _linearInterpolation(double c, double cLow, double cHigh, int iLow, int iHigh) {
    return (((iHigh - iLow) / (cHigh - cLow)) * (c - cLow) + iLow).round();
  }

  @override
  Widget build(BuildContext context) {
    double pm25 = (aqi ?? 0).toDouble();
    int aqiValue = _calculateUS_AQI(pm25);
    
    String status = "Good";
    Color color = Colors.green;
    
    if (aqiValue <= 50) {
      status = "Good";
      color = Colors.green;
    } else if (aqiValue <= 100) {
      status = "Moderate";
      color = Colors.yellow;
    } else if (aqiValue <= 150) {
      status = "Unhealthy (S)";
      color = Colors.orange;
    } else if (aqiValue <= 200) {
      status = "Unhealthy";
      color = Colors.red;
    } else if (aqiValue <= 300) {
      status = "Very Unhealthy";
      color = Colors.purple;
    } else {
      status = "Hazardous";
      color = const Color(0xFF800000);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("AIR QUALITY",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const Spacer(),
        Text("$aqiValue",
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
        Text(status,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color)),
        const Spacer(),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [
                    Colors.green,
                    Colors.yellow,
                    Colors.orange,
                    Colors.red,
                    Colors.purple,
                    Color(0xFF800000)
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment((math.min(aqiValue.toDouble(), 500.0) / 500.0) * 2 - 1, 0),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class GlassBox extends StatelessWidget {
  final Widget child;
  final double height;
  const GlassBox({super.key, required this.child, this.height = 175});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: SizedBox(
            height: height - 32, // Adjusting for 16px padding on top and bottom
            child: child,
          ),
        ),
      ),
    );
  }
}

class InfoBoxContent extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;

  const InfoBoxContent(
      {super.key, required this.title, required this.value, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
        const Spacer(),
        if (subtitle != null)
          Text(subtitle!,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }
}

class UVIndexBox extends StatelessWidget {
  final dynamic uv;
  const UVIndexBox({super.key, this.uv});

  @override
  Widget build(BuildContext context) {
    double uvValue = (uv ?? 0).toDouble();
    String level = "Low";
    if (uvValue > 2) level = "Moderate";
    if (uvValue > 5) level = "High";
    if (uvValue > 7) level = "Very High";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("UV INDEX",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const SizedBox(height: 8),
        Text("${uvValue.round()}",
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
        Text(level,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        const Spacer(),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [
                    Colors.green,
                    Colors.yellow,
                    Colors.orange,
                    Colors.red,
                    Colors.purple
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment((math.min(uvValue, 11.0) / 11.0) * 2 - 1, 0),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class WindBox extends StatelessWidget {
  final dynamic speed;
  final String unit;
  final dynamic dir;
  final dynamic degree;

  const WindBox({super.key, this.speed, required this.unit, this.dir, this.degree});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("WIND",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${speed ?? 0}",
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w200)),
                    Text(unit,
                        style: const TextStyle(fontSize: 16, color: Colors.white70)),
                    const Spacer(),
                    Text("Direction: ${dir ?? 'N'}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white10, width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text("N", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                    Transform.rotate(
                      angle: (degree ?? 0).toDouble() * (math.pi / 180),
                      child: const Icon(Icons.navigation, color: Colors.redAccent, size: 36),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AnalogClockBox extends StatefulWidget {
  final String? localtime;
  const AnalogClockBox({super.key, this.localtime});

  @override
  State<AnalogClockBox> createState() => _AnalogClockBoxState();
}

class _AnalogClockBoxState extends State<AnalogClockBox> {
  late DateTime _currentTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = _currentTime.add(const Duration(seconds: 1));
        });
      }
    });
  }

  void _updateTime() {
    if (widget.localtime != null) {
      try {
        _currentTime = DateTime.parse(widget.localtime!.replaceAll(' ', 'T'));
      } catch (e) {
        _currentTime = DateTime.now();
      }
    } else {
      _currentTime = DateTime.now();
    }
  }

  @override
  void didUpdateWidget(AnalogClockBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localtime != widget.localtime) {
      _updateTime();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("LOCAL TIME",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const Spacer(),
        Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: ClockPainter(_currentTime),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

class ClockPainter extends CustomPainter {
  final DateTime dateTime;

  ClockPainter(this.dateTime);

  @override
  void paint(Canvas canvas, Size size) {
    double centerX = size.width / 2;
    double centerY = size.height / 2;
    Offset center = Offset(centerX, centerY);
    double radius = math.min(centerX, centerY);

    Paint circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    Paint borderPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, circlePaint);
    canvas.drawCircle(center, radius, borderPaint);

    // Hour hand
    double hourAngle = (dateTime.hour % 12 + dateTime.minute / 60) * 30 * math.pi / 180;
    _drawHand(canvas, center, hourAngle, radius * 0.5, 4, Colors.white);

    // Minute hand
    double minuteAngle = (dateTime.minute + dateTime.second / 60) * 6 * math.pi / 180;
    _drawHand(canvas, center, minuteAngle, radius * 0.7, 3, Colors.white70);

    // Second hand
    double secondAngle = dateTime.second * 6 * math.pi / 180;
    _drawHand(canvas, center, secondAngle, radius * 0.8, 1.5, Colors.redAccent);

    // Center dot
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  void _drawHand(Canvas canvas, Offset center, double angle, double length, double width, Color color) {
    Paint handPaint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    double x = center.dx + length * math.sin(angle);
    double y = center.dy - length * math.cos(angle);

    canvas.drawLine(center, Offset(x, y), handPaint);
  }

  @override
  bool shouldRepaint(ClockPainter oldDelegate) {
    return oldDelegate.dateTime != dateTime;
  }
}

class MoonPhaseBox extends StatelessWidget {
  final dynamic phase;
  final dynamic illum;
  const MoonPhaseBox({super.key, this.phase, this.illum});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("MOON PHASE",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        const SizedBox(height: 8),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${phase ?? 'Waning Gibbous'}",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w500)),
                Text("Illumination: ${illum ?? 0}%",
                    style:
                        const TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
            const Spacer(),
            const Flexible(
                child:
                    Icon(Icons.brightness_3, size: 60, color: Colors.amberAccent)),
          ],
        ),
      ],
    );
  }
}
