import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../providers/weather_provider.dart';
import 'weather_details_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().fetchWeatherForAllCities();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, child) {
        final isDark = provider.themeMode == ThemeMode.dark;
        
        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              provider.cancelLoading();
            }
          },
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
              title: Text(
                'Analyse Météo', 
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () {
                  provider.cancelLoading();
                  Navigator.pop(context);
                },
              ),
              actions: [
                IconButton(
                  icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                  onPressed: provider.toggleTheme,
                ),
              ],
            ),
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
                            const Color(0xFFE0C3FC), 
                            const Color(0xFF8EC5FC), 
                          ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                
                // 2. Animated Floating Blobs for a modern feel
                Positioned(
                  top: 50,
                  left: -100,
                  child: TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 2 * 3.14159),
                    duration: const Duration(seconds: 25),
                    builder: (context, double value, child) {
                      return Transform.translate(
                        offset: Offset(40 * math.cos(value), 40 * math.sin(value)),
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark 
                                ? [Colors.blueAccent.withValues(alpha: 0.2), Colors.transparent]
                                : [Colors.white.withValues(alpha: 0.5), Colors.transparent],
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
                    duration: const Duration(seconds: 20),
                    builder: (context, double value, child) {
                      return Transform.translate(
                        offset: Offset(-30 * math.sin(value), 30 * math.cos(value)),
                        child: Container(
                          width: 400,
                          height: 400,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark 
                                ? [Colors.deepPurpleAccent.withValues(alpha: 0.2), Colors.transparent]
                                : [Colors.pinkAccent.withValues(alpha: 0.15), Colors.transparent],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Main Content
                SafeArea(
                  child: Center(
                    child: provider.errorMessage != null
                        ? _buildErrorState(provider)
                        : (provider.isLoading || provider.progress < 1.0)
                            ? _buildLoadingState(provider)
                            : _buildResultsTable(provider),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState(WeatherProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withValues(alpha: isDark ? 0.3 : 0.1),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: CircularPercentIndicator(
                radius: 120.0,
                lineWidth: 15.0,
                animation: true,
                animateFromLastPercent: true,
                animationDuration: 1000,
                curve: Curves.easeOutCubic,
                percent: provider.progress,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${(provider.progress * 100).toInt()}%",
                      style: TextStyle(
                        fontWeight: FontWeight.w900, 
                        fontSize: 42.0,
                        letterSpacing: -1,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const Text(
                      "CHARGEMENT",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                footer: Padding(
                  padding: const EdgeInsets.only(top: 50.0),
                  child: SizedBox(
                    height: 80,
                    child: DefaultTextStyle(
                      style: TextStyle(
                        fontSize: 22.0,
                        color: isDark ? Colors.white : Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                      child: AnimatedTextKit(
                        key: ValueKey(provider.loadingMessage),
                        animatedTexts: [
                          TypewriterAnimatedText(
                            provider.loadingMessage,
                            speed: const Duration(milliseconds: 80),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        totalRepeatCount: 1,
                      ),
                    ),
                  ),
                ),
                circularStrokeCap: CircularStrokeCap.round,
                linearGradient: LinearGradient(
                  colors: isDark 
                    ? [Colors.cyanAccent, Colors.blueAccent, Colors.purpleAccent]
                    : [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withValues(alpha: 0.6)],
                ),
                backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(WeatherProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.red),
          const SizedBox(height: 20),
          Text(
            provider.errorMessage ?? "Une erreur est survenue",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: provider.fetchWeatherForAllCities,
            child: const Text('Réessayer 🔄'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsTable(WeatherProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20.0, bottom: 10.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.white54,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Text(
              "Résultats Météo 🌤️",
              style: TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF2C3E50),
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: provider.weatherData.length,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final weather = provider.weatherData[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : Colors.blueGrey).withValues(alpha: 0.1),
                      blurRadius: 15,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark 
                          ? Colors.black.withValues(alpha: 0.3) 
                          : Colors.white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          onTap: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (context, animation, secondaryAnimation) => WeatherDetailsScreen(weather: weather),
                                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                  return FadeTransition(opacity: animation, child: child);
                                },
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.white10 : Colors.white54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Hero(
                                    tag: 'city-${weather.name}',
                                    child: Image.network(
                                      'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                                      width: 50,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.cloud),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        weather.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold, 
                                          fontSize: 20,
                                          color: isDark ? Colors.white : const Color(0xFF2C3E50),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        weather.description.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.5,
                                          color: isDark ? Colors.white70 : const Color(0xFF546E7A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isDark 
                                        ? [const Color(0xFF4CA1AF), const Color(0xFF2C3E50)]
                                        : [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    "${weather.tempCelsius.toStringAsFixed(1)}°",
                                    style: const TextStyle(
                                      fontSize: 20, 
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(30.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.cyanAccent : Colors.blueAccent).withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: provider.fetchWeatherForAllCities,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: isDark ? const Color(0xFF1E3C72) : Colors.white,
                foregroundColor: isDark ? Colors.white : const Color(0xFF1E3C72),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.refresh_rounded),
                  SizedBox(width: 10),
                  Text(
                    'Relancer l\'analyse', 
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
