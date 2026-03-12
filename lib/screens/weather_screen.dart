import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/country_model.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget_custom.dart';

class WeatherScreen extends StatefulWidget {
  final CountryModel country;
  const WeatherScreen({super.key, required this.country});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().loadWeather(
            widget.country.latitude,
            widget.country.longitude,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final gradient = _resolveGradient(provider.weather?.weatherCode);

        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: gradient[0],
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.country.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Clima actual',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _SourceBadge(
                  label: 'REST API',
                  color: const Color(0xFF06D6A0),
                  icon: Icons.cloud_download_rounded,
                ),
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradient,
              ),
            ),
            child: SafeArea(
              child: _buildBody(context, provider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    if (provider.isLoading) {
      return const LoadingWidget(
        message: 'Obteniendo clima...',
        color: Colors.white,
      );
    }
    if (provider.error != null) {
      return ErrorWidgetCustom(
        error: provider.error!,
        onRetry: () => provider.loadWeather(
          widget.country.latitude,
          widget.country.longitude,
        ),
        textColor: Colors.white,
      );
    }
    if (provider.weather == null) {
      return const Center(
        child: Text(
          'Sin datos de clima',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    final weather = provider.weather!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        children: [
          _MainWeatherCard(weather: weather),
          const SizedBox(height: 16),
          _StatsRow(weather: weather),
          const SizedBox(height: 20),
          if (weather.forecast.isNotEmpty) ...[
            _SectionTitle(title: 'Pronóstico 5 días'),
            const SizedBox(height: 10),
            ...weather.forecast.map((day) => _ForecastCard(day: day)),
          ],
          const SizedBox(height: 16),
          _SourceInfo(),
        ],
      ),
    );
  }

  List<Color> _resolveGradient(int? code) {
    if (code == null) {
      return [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFF0F3460)];
    }
    if (code == 0) {
      return [const Color(0xFF1565C0), const Color(0xFF0D47A1), const Color(0xFF0A2472)];
    }
    if (code <= 3) {
      return [const Color(0xFF37474F), const Color(0xFF263238), const Color(0xFF1C2830)];
    }
    if (code <= 48) {
      return [const Color(0xFF546E7A), const Color(0xFF455A64), const Color(0xFF37474F)];
    }
    if (code <= 65) {
      return [const Color(0xFF1976D2), const Color(0xFF1565C0), const Color(0xFF0D47A1)];
    }
    if (code <= 75) {
      return [const Color(0xFF4A6FA5), const Color(0xFF3D5A8A), const Color(0xFF2E4070)];
    }
    return [const Color(0xFF3949AB), const Color(0xFF303F9F), const Color(0xFF283593)];
  }
}

// ── Main Weather Card ─────────────────────────────────────────

class _MainWeatherCard extends StatelessWidget {
  final WeatherModel weather;
  const _MainWeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    final parts = weather.weatherDescription.split(' ');
    final emoji = parts.isNotEmpty ? parts.last : '🌡️';
    final description =
        parts.length > 1 ? parts.sublist(0, parts.length - 1).join(' ') : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 8),
          Text(
            '${weather.temperature.toStringAsFixed(1)}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 80,
              fontWeight: FontWeight.w900,
              height: 1,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final WeatherModel weather;
  const _StatsRow({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatPill(
            icon: Icons.air_rounded,
            value: '${weather.windspeed.toStringAsFixed(1)} km/h',
            label: 'Viento',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatPill(
            icon: Icons.thermostat_rounded,
            value: '${weather.weatherCode}',
            label: 'Cód. WMO',
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatPill({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Forecast Card ─────────────────────────────────────────────

class _ForecastCard extends StatelessWidget {
  final DailyForecast day;
  const _ForecastCard({required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Text(day.weatherEmoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              day.date,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          // Min temp
          Text(
            '${day.minTemp.toStringAsFixed(0)}°',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          // Barra visual
          SizedBox(
            width: 48,
            height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: ((day.maxTemp - day.minTemp).clamp(0, 40)) / 40,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFFFD166),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Max temp
          Text(
            '${day.maxTemp.toStringAsFixed(0)}°',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

// ── Source Info ───────────────────────────────────────────────

class _SourceInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.white.withValues(alpha: 0.5),
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Fuente: Open-Meteo REST API  ·  GET /v1/forecast',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Source Badge ─────────────────────────────────────────────

class _SourceBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  const _SourceBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
