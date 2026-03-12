import 'package:flutter/material.dart';
import '../models/country_model.dart';

/// Card reutilizable para mostrar un país en la lista
class CountryCard extends StatelessWidget {
  final CountryModel country;
  final VoidCallback onTap;

  const CountryCard({super.key, required this.country, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Bandera
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: country.flagUrl.isNotEmpty
                    ? Image.network(
                        country.flagUrl,
                        width: 58,
                        height: 42,
                        fit: BoxFit.cover,
                        cacheWidth: 116, // 2x para pantallas retina, reduce decodificación
                        loadingBuilder: (_, child, progress) =>
                            progress == null ? child : const _FlagLoader(),
                        errorBuilder: (_, __, ___) => const _FlagLoader(),
                      )
                    : const _FlagLoader(),
              ),
              const SizedBox(width: 14),
              // Datos del país
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      country.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '🏙️ ${country.capital}  ·  ${country.region}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '👥 ${_fmtPop(country.population)}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmtPop(int pop) {
    if (pop >= 1e9) return '${(pop / 1e9).toStringAsFixed(1)}B hab.';
    if (pop >= 1e6) return '${(pop / 1e6).toStringAsFixed(1)}M hab.';
    if (pop >= 1e3) return '${(pop / 1e3).toStringAsFixed(1)}K hab.';
    return '$pop hab.';
  }
}

class _FlagLoader extends StatelessWidget {
  const _FlagLoader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(Icons.flag, color: Colors.grey.shade400),
    );
  }
}
