import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import 'loading_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final isDark = weatherProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Dynamic Mesh Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark 
                  ? [
                      const Color(0xFF0F2027), 
                      const Color(0xFF203A43), 
                      const Color(0xFF2C5364)
                    ]
                  : [
                      const Color(0xFFE0C3FC), // Soft purple
                      const Color(0xFF8EC5FC), // Soft blue
                    ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          
          // 2. Animated Floating Blobs for a modern feel
          Positioned(
            top: -50,
            left: -100,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 2 * 3.14159),
              duration: const Duration(seconds: 20),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(
                    50 * math.cos(value),
                    50 * math.sin(value),
                  ),
                  child: Container(
                    width: 350,
                    height: 350,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: isDark 
                          ? [Colors.blueAccent.withValues(alpha: 0.3), Colors.transparent]
                          : [Colors.white.withValues(alpha: 0.6), Colors.transparent],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: -100,
            right: -50,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 2 * 3.14159),
              duration: const Duration(seconds: 15),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(
                    -40 * math.sin(value),
                    40 * math.cos(value),
                  ),
                  child: Container(
                    width: 450,
                    height: 450,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: isDark 
                          ? [Colors.deepPurpleAccent.withValues(alpha: 0.3), Colors.transparent]
                          : [Colors.pinkAccent.withValues(alpha: 0.2), Colors.transparent],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // 3. Elegant Theme Toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.white54,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: IconButton(
                          icon: Icon(
                            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                            color: isDark ? Colors.amberAccent : Colors.indigoAccent,
                            size: 28,
                          ),
                          onPressed: () => weatherProvider.toggleTheme(),
                          tooltip: 'Changer le thème',
                        ),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 4. Premium Glassmorphism Card with Gradient Border
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 28),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(35),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.5),
                                    Colors.white.withValues(alpha: 0.1),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isDark ? Colors.black : Colors.blueGrey).withValues(alpha: 0.15),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(35),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 30),
                                    decoration: BoxDecoration(
                                      color: isDark 
                                        ? Colors.black.withValues(alpha: 0.2) 
                                        : Colors.white.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(35),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        // 5. 3D-like Glowing Icon
                                        Container(
                                          padding: const EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: (isDark ? Colors.amber : Colors.orange).withValues(alpha: 0.4),
                                                blurRadius: 40,
                                                spreadRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            isDark ? Icons.nights_stay_rounded : Icons.wb_sunny_rounded,
                                            size: 110,
                                            color: isDark ? Colors.amber.shade200 : Colors.orange.shade400,
                                          ),
                                        ),
                                        const SizedBox(height: 35),
                                        
                                        // 6. Modern Typography
                                        Text(
                                          'Météo 221',
                                          style: TextStyle(
                                            fontSize: 42,
                                            fontFamily: 'Roboto', // Replace with a custom font like 'Poppins' if added to pubspec
                                            fontWeight: FontWeight.w900,
                                            color: isDark ? Colors.white : const Color(0xFF2C3E50),
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        
                                        // 7. Refined Subtitle
                                        Text(
                                          'Votre passerelle vers les cieux.\nDécouvrez la météo avec élégance.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: isDark ? Colors.white70 : const Color(0xFF546E7A),
                                            fontWeight: FontWeight.w500,
                                            height: 1.5,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 60),
                            
                            // 8. Pulsing Action Button
                            TweenAnimationBuilder(
                              tween: Tween<double>(begin: 1.0, end: 1.05),
                              duration: const Duration(seconds: 1),
                              curve: Curves.easeInOut,
                              builder: (context, double scale, child) {
                                // Add a simple sine wave for continuous pulsing
                                return Transform.scale(
                                  scale: scale,
                                  child: child,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(40),
                                  gradient: LinearGradient(
                                    colors: isDark 
                                      ? [const Color(0xFF4CA1AF), const Color(0xFF2C3E50)]
                                      : [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isDark ? Colors.cyanAccent : Colors.blueAccent).withValues(alpha: 0.5),
                                      blurRadius: 25,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => const LoadingScreen(),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return FadeTransition(opacity: animation, child: child);
                                        },
                                        transitionDuration: const Duration(milliseconds: 600),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Commencer le voyage',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.white24,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_forward_rounded, 
                                          size: 20, 
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
