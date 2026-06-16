import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';

class HourlyForecast extends StatelessWidget {
  final List<dynamic>? hourlyData;
  const HourlyForecast({super.key, this.hourlyData});

  @override
  Widget build(BuildContext context) {
    if (hourlyData == null) return const SizedBox();
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("HOURLY FORECAST", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70)),
              const Divider(color: Colors.white24),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: hourlyData!.length,
                  itemBuilder: (context, index) {
                    final hour = hourlyData![index];
                    final time = hour['time'].toString().split(' ')[1];
                    return Padding(
                      padding: const EdgeInsets.only(right: 20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(time, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 8),
                          CachedNetworkImage(
                            imageUrl: "https:${hour['condition']['icon']}",
                            width: 24,
                            height: 24,
                            placeholder: (context, url) => const SizedBox(width: 24, height: 24),
                            errorWidget: (context, url, error) => const Icon(Icons.error, size: 12),
                          ),
                          const SizedBox(height: 8),
                          Text("${hour['temp_c'].round()}°"),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TenDayForecast extends StatelessWidget {
  final List<dynamic>? dailyData;
  final bool isCelsius;
  const TenDayForecast({super.key, this.dailyData, this.isCelsius = true});

  @override
  Widget build(BuildContext context) {
    if (dailyData == null) return const SizedBox();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Row(
                children: const [
                  Icon(Icons.calendar_month, size: 14, color: Colors.white70),
                  SizedBox(width: 5),
                  Text("10-DAY FORECAST", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70)),
                ],
              ),
              const Divider(color: Colors.white24),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dailyData!.length,
                itemBuilder: (context, index) {
                  final day = dailyData![index];
                  final date = index == 0 ? "Today" : day['date'].toString().substring(5);
                  
                  final minTemp = isCelsius ? day['day']['mintemp_c'] : day['day']['mintemp_f'];
                  final maxTemp = isCelsius ? day['day']['maxtemp_c'] : day['day']['maxtemp_f'];

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      children: [
                        SizedBox(width: 60, child: Text(date)),
                        CachedNetworkImage(
                          imageUrl: "https:${day['day']['condition']['icon']}",
                          width: 24,
                          height: 24,
                          placeholder: (context, url) => const SizedBox(width: 24, height: 24),
                          errorWidget: (context, url, error) => const Icon(Icons.error, size: 12),
                        ),
                        const Spacer(),
                        Text("${minTemp.round()}°"),
                        const SizedBox(width: 10),
                        Container(
                          width: 80,
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.blue, Colors.orange]),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text("${maxTemp.round()}°"),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
