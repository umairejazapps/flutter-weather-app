import 'package:flutter/material.dart';
import 'dart:async';
import 'package:weather_animation/weather_animation.dart';
import 'weather_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _textController;
  late AnimationController _cloudController;

  @override
  void initState() {
    super.initState();

    // Elegant text fade & gentle lift
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Continuous movement for clouds
    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    // Start sequence
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _textController.forward();
    });

    // Navigate to Main Screen
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const WeatherHomePage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 1000),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _cloudController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060D1B),
      body: Stack(
        children: [
          // 1. Premium Animated Weather Background
          WrapperScene(
            sizeCanvas: Size.infinite,
            colors: const [
              Color(0xff071121),
              Color(0xff122138),
            ],
            children: const [
              // High-quality lightning strikes
              ThunderWidget(
                thunderConfig: ThunderConfig(
                  thunderWidth: 2,
                  blurSigma: 10,
                  // Removed pause parameter to use default and avoid version conflicts
                ),
              ),
              // High-quality rain particles
              RainWidget(
                rainConfig: RainConfig(
                  count: 40,
                  lengthDrop: 12,
                  widthDrop: 1.5,
                  color: Colors.white12,
                ),
              ),
            ],
          ),

          // 2. Custom Animated Clouds drifting across the screen
          AnimatedBuilder(
            animation: _cloudController,
            builder: (context, child) {
              return Stack(
                children: [
                  _buildDriftingCloud(
                    progress: _cloudController.value,
                    top: 120,
                    size: 250,
                    opacity: 0.1,
                    speed: 1.2,
                  ),
                  _buildDriftingCloud(
                    progress: _cloudController.value,
                    top: 300,
                    size: 180,
                    opacity: 0.05,
                    speed: 0.8,
                    reverse: true,
                  ),
                ],
              );
            },
          ),

          // 3. Central Branding
          Center(
            child: FadeTransition(
              opacity: _textController,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_queue_rounded,
                      size: 70,
                      color: Colors.white10,
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Mousam",
                      style: TextStyle(
                        fontSize: 62,
                        fontWeight: FontWeight.w200,
                        color: Colors.white,
                        letterSpacing: 12,
                        shadows: [
                          Shadow(blurRadius: 20, color: Colors.white10),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "A premium weather experience",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.2),
                        letterSpacing: 4,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriftingCloud({
    required double progress,
    required double top,
    required double size,
    required double opacity,
    required double speed,
    bool reverse = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    double left;
    
    if (reverse) {
      left = screenWidth - (progress * speed * (screenWidth + size)) % (screenWidth + size);
    } else {
      left = (progress * speed * (screenWidth + size)) % (screenWidth + size) - size;
    }

    return Positioned(
      top: top,
      left: left,
      child: Opacity(
        opacity: opacity,
        child: Icon(Icons.cloud, size: size, color: Colors.white),
      ),
    );
  }
}
