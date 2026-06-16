import 'package:flutter/material.dart';
import 'package:weather_animation/weather_animation.dart';

class BackgroundAnimations extends StatelessWidget {
  final String weatherCondition;
  final bool isDay;

  const BackgroundAnimations({
    super.key,
    required this.weatherCondition,
    this.isDay = true,
  });

  @override
  Widget build(BuildContext context) {
    final List<Color> bgColors = _getBackgroundColors();
    final List<Widget> weatherWidgets = _getWeatherWidgets();

    return WrapperScene(
      sizeCanvas: MediaQuery.of(context).size,
      colors: bgColors,
      children: weatherWidgets,
    );
  }

  List<Color> _getBackgroundColors() {
    if (!isDay) {
      if (weatherCondition == "Rainy" || weatherCondition == "Thunder") {
        return [const Color(0xff0a111a), const Color(0xff05090e)];
      } else if (weatherCondition == "Cloudy") {
        return [const Color(0xff1a1c24), const Color(0xff0a0b10)];
      } else {
        return [const Color(0xff0d1b2a), const Color(0xff000000)];
      }
    } else {
      if (weatherCondition == "Thunder") {
        return [const Color(0xff4a5568), const Color(0xff2d3748)];
      } else if (weatherCondition == "Rainy") {
        return [const Color(0xff4e7ea8), const Color(0xff2b5876)];
      } else if (weatherCondition == "Cloudy") {
        return [const Color(0xff90a4ae), const Color(0xff546e7a)];
      } else {
        return [const Color(0xff4fc3f7), const Color(0xff0288d1)];
      }
    }
  }

  List<Widget> _getWeatherWidgets() {
    final List<Widget> widgets = [];

    // 1. Base Layer: Sun or Moon
    if (isDay) {
      widgets.add(const SunWidget(
        sunConfig: SunConfig(
          width: 250, // Slightly smaller for better perf
          blurSigma: 15,
        ),
      ));
    } else {
      widgets.add(
        const ColorFiltered(
          colorFilter: ColorFilter.mode(Colors.grey, BlendMode.srcIn),
          child: SunWidget(
            sunConfig: SunConfig(width: 180, blurSigma: 10),
          ),
        ),
      );
    }

    // 2. Weather Overlay Layer - Optimized particle counts
    if (weatherCondition == "Thunder") {
      widgets.add(const ThunderWidget());
      widgets.add(const RainWidget(
        rainConfig: RainConfig(count: 30), // Reduced from default
      ));
      widgets.add(const CloudWidget(
        cloudConfig: CloudConfig(size: 200),
      ));
    } else if (weatherCondition == "Rainy") {
      widgets.add(const RainWidget(
        rainConfig: RainConfig(count: 40), // Balanced for visual and perf
      ));
      widgets.add(const CloudWidget(
        cloudConfig: CloudConfig(size: 220),
      ));
    } else {
      widgets.add(const CloudWidget(
        cloudConfig: CloudConfig(size: 200, color: Colors.white24),
      ));
    }

    return widgets;
  }
}
