import 'package:flutter/material.dart';

/// Bannière de catégorie qui affiche l'image ENTIÈRE (sans rognage).
///
/// La hauteur suit automatiquement le ratio réel de l'image (BoxFit.fitWidth),
/// et la largeur est limitée pour que la bannière ne devienne pas
/// démesurée sur grand écran (tablette, web).
class CategoryBanner extends StatelessWidget {
  const CategoryBanner({
    super.key,
    required this.imagePath,
    required this.label,
    required this.icon,
    this.maxWidth = 640,
    this.borderRadius = 24,
  });

  final String imagePath; // ex. category.image
  final String label; // ex. category.label
  final IconData icon; // ex. category.icon
  final double maxWidth;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              // fitWidth : toute la largeur, hauteur = ratio natif de l'image
              Image.asset(
                imagePath,
                width: double.infinity,
                fit: BoxFit.fitWidth,
                filterQuality: FilterQuality.high,
              ),
              // léger dégradé en bas pour la lisibilité du texte
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.25),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 12,
                child: Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
