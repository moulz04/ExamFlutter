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
        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              provider.cancelLoading();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Analyse Météo'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () {
                  provider.cancelLoading();
                  Navigator.pop(context);
                },
              ),
              actions: [
                IconButton(
                  icon: Icon(provider.themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
                  onPressed: provider.toggleTheme,
                ),
              ],
            ),
            body: Center(
              child: provider.errorMessage != null
                  ? _buildErrorState(provider)
                  : (provider.isLoading || provider.progress < 1.0)
                      ? _buildLoadingState(provider)
                      : _buildResultsTable(provider),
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
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            "Résultats Météo 🌤️",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: provider.weatherData.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final weather = provider.weatherData[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Hero(
                    tag: 'city-${weather.name}',
                    child: Image.network(
                      'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                      width: 50,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.cloud),
                    ),
                  ),
                  title: Text(
                    weather.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Text(weather.description),
                  trailing: Text(
                    "${weather.tempCelsius.toStringAsFixed(1)}°C",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WeatherDetailsScreen(weather: weather),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton(
            onPressed: provider.fetchWeatherForAllCities,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Recommencer 🔄', style: TextStyle(fontSize: 18)),
          ),
        ),
      ],
    );
  }
}
