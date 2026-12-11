import 'package:flutter/material.dart';

/// Illustration et message affichés quand la liste est vide.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title = 'Aucune tâche',
    this.message = 'Appuyez sur « Nouvelle tâche » pour commencer.',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final imageWidth = (screenSize.width * 0.72).clamp(180.0, 420.0).toDouble();
    final imageHeight = (screenSize.height * 0.24)
        .clamp(120.0, 240.0)
        .toDouble();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty.png',
              width: imageWidth,
              height: imageHeight,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
