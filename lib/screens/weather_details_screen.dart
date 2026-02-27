import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/weather_model.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';

class WeatherDetailsScreen extends StatefulWidget {
  final WeatherModel weather;

  const WeatherDetailsScreen({super.key, required this.weather});

  @override
  State<WeatherDetailsScreen> createState() => _WeatherDetailsScreenState();
}

class _WeatherDetailsScreenState extends State<WeatherDetailsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          widget.weather.name,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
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
            top: -50,
            right: -100,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 2 * 3.14159),
              duration: const Duration(seconds: 22),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(40 * math.cos(value), 40 * math.sin(value)),
                  child: Container(
                    width: 350,
                    height: 350,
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
            bottom: -50,
            left: -100,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 2 * 3.14159),
              duration: const Duration(seconds: 18),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(-30 * math.sin(value), 30 * math.cos(value)),
                  child: Container(
                    width: 450,
                    height: 450,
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

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWeatherHeader(context, isDark),
                    _buildWeatherInfo(context, isDark),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: Text(
                        'Localisation',
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                    _buildMap(context, isDark),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherHeader(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.blueGrey).withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: BoxDecoration(
              color: isDark 
                ? Colors.black.withValues(alpha: 0.2) 
                : Colors.white.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Hero(
                  tag: 'city-${widget.weather.name}',
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.white54,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isDark ? Colors.amber : Colors.orangeAccent).withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Image.network(
                      'https://openweathermap.org/img/wn/${widget.weather.icon}@4x.png',
                      width: 120,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.cloud, size: 80),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "${widget.weather.tempCelsius.toStringAsFixed(1)}°C",
                  style: TextStyle(
                    fontSize: 72, 
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF2C3E50),
                    letterSpacing: -2,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black38 : Colors.white60,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.weather.description.toUpperCase(),
                    style: TextStyle(
                      fontSize: 16, 
                      letterSpacing: 3, 
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.cyanAccent : Colors.indigoAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoCard(context, Icons.water_drop, "Humidité", "${widget.weather.main.humidity}%", isDark),
          _buildInfoCard(context, Icons.air, "Vent", "${widget.weather.wind.speed} km/h", isDark),
          _buildInfoCard(context, Icons.compress, "Pression", "${widget.weather.main.pressure} hPa", isDark),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, IconData icon, String label, String value, bool isDark) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : Colors.blueGrey).withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: isDark 
                  ? Colors.black.withValues(alpha: 0.3) 
                  : Colors.white.withValues(alpha: 0.6),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.white54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon, 
                      color: isDark ? Colors.cyanAccent : Colors.indigoAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    label, 
                    style: TextStyle(
                      fontSize: 12, 
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white60 : const Color(0xFF546E7A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value, 
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : const Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMap(BuildContext context, bool isDark) {
    final LatLng cityLocation = LatLng(widget.weather.coord.lat, widget.weather.coord.lon);
    
    return Container(
      height: 300,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.blueGrey).withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: cityLocation,
                initialZoom: 11.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app_meteo',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: cityLocation,
                      width: 80,
                      height: 80,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.redAccent,
                          size: 45,
                        ),
                      ),
                    ),
                  ],
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      'OpenStreetMap contributors',
                      onTap: () {}, // Optional
                    ),
                  ],
                ),
              ],
            ),
            // Map Glass Overlay Border
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

