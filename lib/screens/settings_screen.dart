import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sort_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _ask(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final sort = context.watch<SortProvider>();
    final accent = settings.accent;
    final onBg = settings.backgroundIsDark ? AppColors.onDark : AppColors.text;
    final onBgMuted =
        settings.backgroundIsDark ? AppColors.onDarkMuted : AppColors.muted;
    final small = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(small ? 12 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- En-tête ----------
                  LayoutBuilder(builder: (context, c) {
                    final narrow = c.maxWidth < 600;
                    final titleBlock = Row(
                      children: [
                        Icon(Icons.settings,
                            size: narrow ? 36 : 44, color: accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Réglages',
                                  style: TextStyle(
                                      fontSize: narrow ? 24 : 30,
                                      fontWeight: FontWeight.w700,
                                      color: onBg)),
                              Text('Personnalisez votre expérience RoboSort',
                                  style: TextStyle(color: onBgMuted)),
                            ],
                          ),
                        ),
                      ],
                    );
                    final pill = _ModePill(
                      isDark: settings.isDark,
                      onChanged: (dark) =>
                          context.read<SettingsProvider>().setDark(dark),
                    );
                    if (narrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          titleBlock,
                          const SizedBox(height: 12),
                          pill,
                        ],
                      );
                    }
                    return Row(children: [Expanded(child: titleBlock), pill]);
                  }),
                  const SizedBox(height: 20),

                  // ---------- Apparence ----------
                  _Panel(
                    icon: Icons.palette,
                    title: 'Apparence',
                    subtitle: 'Personnalisez l\'apparence de l\'application',
                    trailing: OutlinedButton.icon(
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Réinitialiser par défaut'),
                      onPressed: () async {
                        final ok = await _ask(
                          context,
                          title: 'Restaurer les paramètres par défaut ?',
                          message:
                              'Vos préférences d\'apparence et de configuration seront réinitialisées.',
                          confirmLabel: 'Restaurer',
                        );
                        if (ok && context.mounted) {
                          context.read<SettingsProvider>().restoreDefaults();
                          context
                              .read<SortProvider>()
                              .setConfirmationEnabled(true);
                          _toast(context, 'Paramètres restaurés.');
                        }
                      },
                    ),
                    child: _Columns(
                      flex: const [4, 4, 6],
                      children: [
                        _SubPanel(
                          icon: Icons.brightness_6_outlined,
                          title: 'Mode d\'affichage',
                          child: SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                  value: false,
                                  icon: Icon(Icons.light_mode_outlined),
                                  label: Text('Clair')),
                              ButtonSegment(
                                  value: true,
                                  icon: Icon(Icons.dark_mode_outlined),
                                  label: Text('Sombre')),
                            ],
                            selected: {settings.isDark},
                            onSelectionChanged: (v) => context
                                .read<SettingsProvider>()
                                .setDark(v.first),
                          ),
                        ),
                        _SubPanel(
                          icon: Icons.water_drop_outlined,
                          title: 'Couleur principale',
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (var i = 0;
                                  i < SettingsProvider.accents.length;
                                  i++)
                                Tooltip(
                                  message: SettingsProvider.accents[i].name,
                                  child: GestureDetector(
                                    onTap: () => context
                                        .read<SettingsProvider>()
                                        .setAccent(i),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color:
                                            SettingsProvider.accents[i].color,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: settings.accentIndex == i
                                              ? AppColors.accentDark
                                              : Colors.transparent,
                                          width: 3,
                                        ),
                                      ),
                                      child: settings.accentIndex == i
                                          ? const Icon(Icons.check,
                                              color: Colors.white, size: 20)
                                          : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        _SubPanel(
                          icon: Icons.image_outlined,
                          title: 'Fond d\'écran',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (var i = 0;
                                      i <
                                          SettingsProvider
                                              .backgroundNames.length;
                                      i++)
                                    _BackgroundThumb(
                                      index: i,
                                      label:
                                          SettingsProvider.backgroundNames[i],
                                      selected: settings.backgroundIndex == i,
                                      accent: accent,
                                      isDark: settings.isDark,
                                      onTap: () => context
                                          .read<SettingsProvider>()
                                          .setBackground(i),
                                    ),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: () => context
                                    .read<SettingsProvider>()
                                    .setBackground(0),
                                icon: const Icon(Icons.undo, size: 18),
                                label: const Text('Revenir au fond original'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---------- Gestion du tri ----------
                  _Panel(
                    icon: Icons.inventory_2_outlined,
                    title: 'Gestion du tri',
                    subtitle: 'Gérez les paramètres de la machine virtuelle',
                    child: _Columns(
                      flex: const [1, 1, 1],
                      children: [
                        _SubPanel(
                          icon: Icons.verified_user_outlined,
                          title: 'Confirmation avant tri',
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Demander une confirmation avant chaque opération de tri.',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              ),
                              Switch(
                                value: sort.confirmationEnabled,
                                onChanged: (v) {
                                  context
                                      .read<SortProvider>()
                                      .setConfirmationEnabled(v);
                                  context
                                      .read<SettingsProvider>()
                                      .setConfirmation(v);
                                },
                              ),
                            ],
                          ),
                        ),
                        _SubPanel(
                          icon: Icons.refresh,
                          title: 'Réinitialiser les compteurs',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Remettre tous les compteurs à zéro.',
                                  style: TextStyle(color: AppColors.muted)),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonalIcon(
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Réinitialiser'),
                                  onPressed: () async {
                                    final ok = await _ask(
                                      context,
                                      title: 'Réinitialiser les compteurs ?',
                                      message:
                                          'Tous les compteurs seront remis à zéro. L\'historique est conservé.',
                                      confirmLabel: 'Réinitialiser',
                                    );
                                    if (ok && context.mounted) {
                                      context
                                          .read<SortProvider>()
                                          .resetCounters();
                                      _toast(
                                          context, 'Compteurs remis à zéro.');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SubPanel(
                          icon: Icons.delete_outline,
                          iconColor: const Color(0xFFD64550),
                          title: 'Effacer l\'historique',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                  'Supprimer tout l\'historique des opérations.',
                                  style: TextStyle(color: AppColors.muted)),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFADADD),
                                    foregroundColor: const Color(0xFFB3261E),
                                  ),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Supprimer'),
                                  onPressed: () async {
                                    final ok = await _ask(
                                      context,
                                      title: 'Effacer l\'historique ?',
                                      message:
                                          'Toutes les opérations enregistrées seront supprimées. Les compteurs sont conservés.',
                                      confirmLabel: 'Supprimer',
                                    );
                                    if (ok && context.mounted) {
                                      context
                                          .read<SortProvider>()
                                          .clearHistory();
                                      _toast(context, 'Historique effacé.');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---------- À propos ----------
                  _Panel(
                    icon: Icons.info,
                    title: 'À propos',
                    subtitle: 'À propos de RoboSort',
                    child: Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.recycling,
                                  color: Colors.white, size: 30),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('RoboSort',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700)),
                                Text('Smart Sorting, Smarter Future',
                                    style: TextStyle(color: AppColors.muted)),
                              ],
                            ),
                          ],
                        ),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Version : 1.0.0'),
                            Text(
                                'Application de simulation intelligente du tri des déchets.',
                                style: TextStyle(color: AppColors.muted)),
                            Text.rich(
                              TextSpan(children: [
                                TextSpan(
                                    text:
                                        'Une application développée par notre équipe '),
                                WidgetSpan(
                                  child: Icon(Icons.favorite,
                                      size: 16, color: AppColors.accentDark),
                                ),
                              ]),
                            ),
                          ],
                        ),
                      ],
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
}

/// Pastille « Mode clair » en haut à droite.
class _ModePill extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChanged;
  const _ModePill({required this.isDark, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              color: AppColors.text),
          const SizedBox(width: 8),
          Flexible(
            child: Text(isDark ? 'Mode sombre' : 'Mode clair',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.text)),
          ),
          const SizedBox(width: 4),
          Switch(value: !isDark, onChanged: (light) => onChanged(!light)),
        ],
      ),
    );
  }
}

/// Grande carte arrondie avec en-tête (icône, titre, sous-titre).
class _Panel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget child;

  const _Panel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<SettingsProvider>().accent;
    final small = MediaQuery.of(context).size.width < 600;
    // Les cartes sont claires dans les deux modes : on force un thème clair.
    final lightTheme = Theme.of(context).copyWith(
      colorScheme:
          ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light),
    );

    return Theme(
      data: lightTheme,
      child: Container(
        padding: EdgeInsets.all(small ? 14 : 18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.text),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints:
                        const BoxConstraints(minWidth: 200, maxWidth: 620),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 30, color: AppColors.accentDark),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700)),
                              Text(subtitle,
                                  style:
                                      const TextStyle(color: AppColors.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Bloc intérieur légèrement transparent (une « colonne » de la maquette).
class _SubPanel extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _SubPanel({
    required this.icon,
    required this.title,
    required this.child,
    this.iconColor = AppColors.accentDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(110),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// En ligne sur grand écran, empilé sur petit écran.
class _Columns extends StatelessWidget {
  final List<Widget> children;
  final List<int> flex;
  const _Columns({required this.children, required this.flex});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 760) {
        return Column(
          children: [
            for (final w in children)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(width: double.infinity, child: w),
              ),
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(flex: flex[i], child: children[i]),
            ],
          ],
        ),
      );
    });
  }
}

class _BackgroundThumb extends StatelessWidget {
  final int index;
  final String label;
  final bool selected;
  final bool isDark;
  final Color accent;
  final VoidCallback onTap;

  const _BackgroundThumb({
    required this.index,
    required this.label,
    required this.selected,
    required this.isDark,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 84,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: selected ? accent : AppColors.border,
                      width: selected ? 3 : 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: AppBackground(
                    index: index,
                    dark: isDark,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              if (selected)
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: accent,
                    child:
                        const Icon(Icons.check, size: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}