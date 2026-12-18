import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Carte bleu clair de RoboSort. Tout ce qu'elle contient (textes, icônes,
/// ListTile) devient sombre, donc lisible sur la carte claire.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final inner = base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      iconTheme: base.iconTheme.copyWith(color: AppColors.text),
      listTileTheme: const ListTileThemeData(
        textColor: AppColors.text,
        iconColor: AppColors.muted,
      ),
      dividerColor: AppColors.border,
    );
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.card,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Theme(
        data: inner,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}