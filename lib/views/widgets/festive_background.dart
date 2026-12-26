import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import '../../utils/image_utils.dart';

/// Fond festif : photo floutée d'une salle de fête + léger voile coloré.
class FestiveBackground extends StatelessWidget {
  final Widget child;

  /// Photo de salle utilisée en fond (tu peux en choisir une autre).
  static const _photo =
      'https://res.cloudinary.com/jdmz9fs6/image/upload/pyramide1';

  const FestiveBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Dégradé de secours (si la photo ne charge pas ou hors connexion)
        Container(
          decoration: const BoxDecoration(gradient: AppColors.festiveGradient),
        ),

        // Photo de la salle, floutée par Cloudinary
        Image.network(
          cloudinaryBlur(_photo, blur: 800),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),

        // Voile léger : la salle reste visible, le texte reste lisible
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.plum.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.25),
                AppColors.plum.withValues(alpha: 0.70),
              ],
            ),
          ),
        ),

        child,
      ],
    );
  }
}