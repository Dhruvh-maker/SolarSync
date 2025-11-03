import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:solarsync/Screens/Login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SolarSyncApp());
}

class SolarSyncApp extends StatelessWidget {
  const SolarSyncApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SolarSync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFD4FF00),
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        brightness: Brightness.dark,
      ),
      home: const SolarSyncSplashScreen(),
    );
  }
}

class SolarSyncSplashScreen extends StatefulWidget {
  const SolarSyncSplashScreen({Key? key}) : super(key: key);

  @override
  State<SolarSyncSplashScreen> createState() => _SolarSyncSplashScreenState();
}

class _SolarSyncSplashScreenState extends State<SolarSyncSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _sunController;
  late AnimationController _raysController;
  late AnimationController _circleController;
  late AnimationController _textController;
  late AnimationController _fadeController;

  late Animation<double> _sunScale;
  late Animation<double> _raysRotation;
  late Animation<double> _circleExpand;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    // Sun scale animation
    _sunController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _sunScale = CurvedAnimation(
      parent: _sunController,
      curve: Curves.elasticOut,
    );

    // Rays rotation animation
    _raysController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _raysRotation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _raysController, curve: Curves.easeInOut),
    );

    // Circle expand animation
    _circleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _circleExpand = CurvedAnimation(
      parent: _circleController,
      curve: Curves.easeOutCubic,
    );

    // Text animations
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _textFade = CurvedAnimation(parent: _textController, curve: Curves.easeIn);
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
        );

    // Fade out animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeOut = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _sunController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    _circleController.forward();
    _raysController.repeat();

    await Future.delayed(const Duration(milliseconds: 600));
    _textController.forward();
  }

  void _navigateToLogin() {
    _fadeController.forward().then((_) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _sunController.dispose();
    _raysController.dispose();
    _circleController.dispose();
    _textController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: FadeTransition(
        opacity: _fadeOut,
        child: Stack(
          children: [
            // Gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
                ),
              ),
            ),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated solar panel icon
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Expanding circles
                        AnimatedBuilder(
                          animation: _circleExpand,
                          builder: (context, child) {
                            return Container(
                              width: 180 * _circleExpand.value,
                              height: 180 * _circleExpand.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFD4FF00).withOpacity(
                                    0.2 * (1 - _circleExpand.value),
                                  ),
                                  width: 2,
                                ),
                              ),
                            );
                          },
                        ),

                        // Rotating rays
                        AnimatedBuilder(
                          animation: _raysRotation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _raysRotation.value,
                              child: child,
                            );
                          },
                          child: CustomPaint(
                            size: const Size(160, 160),
                            painter: RaysPainter(),
                          ),
                        ),

                        // Sun/Solar icon
                        ScaleTransition(
                          scale: _sunScale,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFFD4FF00), Color(0xFFB8E600)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFD4FF00,
                                  ).withOpacity(0.5),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.bolt,
                                size: 60,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // App name with animation
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Column(
                        children: [
                          const Text(
                            'SolarSync',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 30,
                                height: 2,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      Color(0xFFD4FF00),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Power Your Future',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFD4FF00),
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 30,
                                height: 2,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFD4FF00),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),

                  // Loading indicator
                  FadeTransition(
                    opacity: _textFade,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFD4FF00),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for sun rays
class RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4FF00).withOpacity(0.3)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final rayLength = size.width / 2;

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4);
      final startRadius = rayLength * 0.5;
      final endRadius = rayLength;

      final start = Offset(
        center.dx + startRadius * math.cos(angle),
        center.dy + startRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + endRadius * math.cos(angle),
        center.dy + endRadius * math.sin(angle),
      );

      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Dummy Home Screen
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SolarSync Home'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.solar_power, size: 100, color: Color(0xFFD4FF00)),
            const SizedBox(height: 20),
            const Text(
              'Welcome to SolarSync!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your solar monitoring app',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
