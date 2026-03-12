import 'package:flutter/material.dart';

/// Widget de error reutilizable con botón de reintentar
class ErrorWidgetCustom extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final Color textColor;

  const ErrorWidgetCustom({
    super.key,
    required this.error,
    required this.onRetry,
    this.textColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              '¡Ups! Algo salió mal',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}