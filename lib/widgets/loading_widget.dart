import 'package:flutter/material.dart';

/// Widget de carga reutilizable
class LoadingWidget extends StatelessWidget {
  final String message;
  final Color color;

  const LoadingWidget({
    super.key,
    this.message = 'Cargando...',
    this.color = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: color == Colors.white
                  ? Colors.white
                  : Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 18),
            Text(
              message,
              style: TextStyle(color: color, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}