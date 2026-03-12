import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/country_model.dart';
import '../providers/country_detail_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget_custom.dart';
import 'weather_screen.dart';

class CountryDetailScreen extends StatefulWidget {
  final CountryModel country;
  const CountryDetailScreen({super.key, required this.country});

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.country.cca2.isNotEmpty) {
        context
            .read<CountryDetailProvider>()
            .loadCountryDetail(widget.country.cca2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _StatRow(country: widget.country),
                const SizedBox(height: 20),
                _RestCard(country: widget.country),
                const SizedBox(height: 14),
                _GraphQLSection(country: widget.country),
                const SizedBox(height: 20),
                _WeatherButton(
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, animation, __) =>
                          WeatherScreen(country: widget.country),
                      transitionsBuilder: (_, animation, __, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: const Color(0xFF1A1A2E),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _SourceBadge(
            label: 'GraphQL',
            color: const Color(0xFFB57BEE),
            icon: Icons.hub_rounded,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
        title: Text(
          widget.country.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 17,
            letterSpacing: -0.3,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            widget.country.flagUrl.isNotEmpty
                ? Image.network(
                    widget.country.flagUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: Color(0xFF0F3460)),
                  )
                : const ColoredBox(color: Color(0xFF0F3460)),
            // Overlay gradiente
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat Row ─────────────────────────────────────────────────

class _StatRow extends StatelessWidget {
  final CountryModel country;
  const _StatRow({required this.country});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.people_alt_rounded,
              color: const Color(0xFF4361EE),
              label: 'Población',
              value: _fmt(country.population),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.public_rounded,
              color: const Color(0xFF06D6A0),
              label: 'Región',
              value: country.region,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.badge_rounded,
              color: const Color(0xFFFF6B6B),
              label: 'ISO',
              value: country.cca2,
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int pop) {
    if (pop >= 1e9) return '${(pop / 1e9).toStringAsFixed(1)}B';
    if (pop >= 1e6) return '${(pop / 1e6).toStringAsFixed(1)}M';
    if (pop >= 1e3) return '${(pop / 1e3).toStringAsFixed(1)}K';
    return pop.toString();
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECF4)),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF1A1A2E),
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── REST Card ────────────────────────────────────────────────

class _RestCard extends StatelessWidget {
  final CountryModel country;
  const _RestCard({required this.country});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8ECF4)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: const Color(0xFF06D6A0).withValues(alpha: 0.08),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(19),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF06D6A0).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.cloud_rounded,
                      size: 17,
                      color: Color(0xFF059A74),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Datos REST API',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF059A74),
                    ),
                  ),
                ],
              ),
            ),
            // Filas
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.location_city_rounded,
                    color: const Color(0xFF4361EE),
                    label: 'Capital',
                    value: country.capital,
                  ),
                  _DetailRow(
                    icon: Icons.public_rounded,
                    color: const Color(0xFF06D6A0),
                    label: 'Región',
                    value: country.region,
                  ),
                  _DetailRow(
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFFFF6B6B),
                    label: 'Población',
                    value: _fmt(country.population),
                  ),
                  _DetailRow(
                    icon: Icons.badge_rounded,
                    color: const Color(0xFFFFA500),
                    label: 'Código ISO',
                    value: country.cca2,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int pop) {
    if (pop >= 1e9) return '${(pop / 1e9).toStringAsFixed(1)} B';
    if (pop >= 1e6) return '${(pop / 1e6).toStringAsFixed(1)} M';
    if (pop >= 1e3) return '${(pop / 1e3).toStringAsFixed(1)} K';
    return pop.toString();
  }
}

// ── GraphQL Section ──────────────────────────────────────────

class _GraphQLSection extends StatelessWidget {
  final CountryModel country;
  const _GraphQLSection({required this.country});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Consumer<CountryDetailProvider>(
        builder: (context, provider, _) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8ECF4)),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB57BEE).withValues(alpha: 0.08),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(19),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFB57BEE).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.hub_rounded,
                          size: 17,
                          color: Color(0xFF8B3FD1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Datos GraphQL API',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF8B3FD1),
                        ),
                      ),
                    ],
                  ),
                ),

                // Contenido
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: LoadingWidget(
                      message: 'Consultando vía GraphQL...',
                    ),
                  )
                else if (provider.error != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ErrorWidgetCustom(
                      error: provider.error!,
                      onRetry: () =>
                          provider.loadCountryDetail(country.cca2),
                    ),
                  )
                else if (provider.countryDetail == null)
                  const SizedBox(height: 8)
                else
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.flag_rounded,
                          color: const Color(0xFF8B3FD1),
                          label: 'País',
                          value: provider.countryDetail!.name,
                        ),
                        _DetailRow(
                          icon: Icons.location_city_rounded,
                          color: const Color(0xFF4361EE),
                          label: 'Capital',
                          value: provider.countryDetail!.capital,
                        ),
                        _DetailRow(
                          icon: Icons.attach_money_rounded,
                          color: const Color(0xFF06D6A0),
                          label: 'Moneda',
                          value: provider.countryDetail!.currency,
                        ),
                        if (provider.countryDetail!.languages.isNotEmpty)
                          _DetailRow(
                            icon: Icons.language_rounded,
                            color: const Color(0xFFFF6B6B),
                            label: 'Idiomas',
                            value:
                                provider.countryDetail!.languages.join(', '),
                            isLast: true,
                          ),
                        const SizedBox(height: 12),
                        // Info box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B3FD1)
                                .withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF8B3FD1)
                                  .withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('💡', style: TextStyle(fontSize: 14)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'GraphQL devuelve solo los campos solicitados (name, capital, currency, languages), mientras que REST enviaría todos los campos del recurso.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: const Color(0xFF8B3FD1)
                                        .withValues(alpha: 0.85),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Weather Button ────────────────────────────────────────────

class _WeatherButton extends StatelessWidget {
  final VoidCallback onTap;
  const _WeatherButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4361EE), Color(0xFF3A56D4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4361EE).withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.cloud_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ver Clima',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Fuente: REST API · Open-Meteo',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail Row ────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: Colors.grey.shade100),
      ],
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
