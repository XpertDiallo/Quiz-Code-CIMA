import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/rewards.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.stateOf(context);
    final scheme = Theme.of(context).colorScheme;
    return AppPage(
      children: [
        Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.tertiary],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.guestName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text('Compte local · accès complet offline'),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: () => _editName(context),
                    child: Text(
                      'Modifier le nom',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            StatChip(
              icon: Icons.bolt_rounded,
              value: '${state.xp}',
              label: 'XP',
              color: const Color(0xFF3A86FF),
            ),
            const SizedBox(width: 9),
            StatChip(
              icon: Icons.monetization_on_rounded,
              value: formatNumber(state.coins),
              label: 'Coins',
              color: const Color(0xFFFFB703),
            ),
            const SizedBox(width: 9),
            StatChip(
              icon: Icons.emoji_events_rounded,
              value: '${state.bestJackpotLevel}/15',
              label: 'Jackpot',
              color: const Color(0xFF9C27B0),
            ),
          ],
        ),
        SectionTitle(
          'Badges',
          subtitle:
              '${state.badges.length} sur ${badgeDefinitions.length} débloqués',
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: badgeDefinitions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.38,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final badge = badgeDefinitions[index];
            final unlocked = state.badges.contains(badge.key);
            return Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: unlocked
                    ? badge.color.withValues(alpha: 0.11)
                    : scheme.surface,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: unlocked
                      ? badge.color.withValues(alpha: 0.45)
                      : scheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: unlocked
                        ? badge.color.withValues(alpha: 0.18)
                        : scheme.surfaceContainerHighest,
                    child: Icon(
                      unlocked ? badge.icon : Icons.lock_outline_rounded,
                      color: unlocked ? badge.color : scheme.outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badge.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: unlocked ? null : scheme.outline,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          badge.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SectionTitle(
          'Boutique de thèmes',
          subtitle: 'Dépense tes CIMA Coins pour personnaliser l’application',
        ),
        ...appThemes.map((theme) {
          final unlocked = state.unlockedThemes.contains(theme.key);
          final selected = state.themeKey == theme.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ThemeShopCard(
              key: Key('theme_card_${theme.key}'),
              theme: theme,
              unlocked: unlocked,
              selected: selected,
              onPressed: () => _selectTheme(context, theme),
            ),
          );
        }),
        const SectionTitle('Réglages'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text(
                  'Mode sombre',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                value: state.darkMode,
                onChanged: state.setDarkMode,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_outlined),
                title: const Text(
                  'Sons',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                value: state.soundEnabled,
                onChanged: state.setSound,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.vibration_rounded),
                title: const Text(
                  'Vibrations',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                value: state.hapticsEnabled,
                onChanged: state.setHaptics,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text(
                  'À propos',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text(
                  'Quiz Code CIMA · Version 1.1.0 · Code 2019',
                ),
                onTap: () => _showAbout(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: scheme.error,
                ),
                title: Text(
                  'Réinitialiser la progression',
                  style: TextStyle(
                    color: scheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onTap: () => _reset(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Les récompenses et CIMA Coins sont entièrement virtuels et sans valeur monétaire.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _editName(BuildContext context) async {
    final state = AppScope.stateOf(context);
    final controller = TextEditingController(text: state.guestName);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nom du profil local'),
        content: TextField(
          controller: controller,
          maxLength: 30,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nom affiché',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) await state.updateGuestName(value);
  }

  Future<void> _selectTheme(
    BuildContext context,
    AppThemeDefinition theme,
  ) async {
    final state = AppScope.stateOf(context);
    final success = await state.purchaseTheme(theme.key, theme.price);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tu n’as pas encore assez de CIMA Coins.'),
        ),
      );
    }
  }

  Future<void> _reset(BuildContext context) async {
    final state = AppScope.stateOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tout réinitialiser ?'),
        content: const Text(
          'Scores, badges, thèmes et historique seront définitivement supprimés de cet appareil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.resetProgress();
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Quiz Code CIMA',
      applicationVersion: '1.1.0',
      applicationIcon: const Icon(Icons.shield_rounded, size: 46),
      children: const [
        Text(
          'Application éducative offline fondée exclusivement sur la banque QCM du Code CIMA 2019.',
        ),
        SizedBox(height: 8),
        Text(
          'Les scores, XP, badges, thèmes et CIMA Coins sont virtuels et stockés uniquement sur cet appareil.',
        ),
      ],
    );
  }
}

class _ThemeShopCard extends StatelessWidget {
  const _ThemeShopCard({
    super.key,
    required this.theme,
    required this.unlocked,
    required this.selected,
    required this.onPressed,
  });

  final AppThemeDefinition theme;
  final bool unlocked;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = selected
        ? 'Thème actif'
        : unlocked
        ? 'Débloqué'
        : '${formatNumber(theme.price)} CIMA Coins';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected
              ? theme.seed.withValues(alpha: 0.65)
              : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [theme.seed, theme.accent]),
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: theme.seed.withValues(alpha: 0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(theme.icon, color: Colors.white, size: 29),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  theme.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      unlocked
                          ? Icons.lock_open_rounded
                          : Icons.monetization_on_rounded,
                      size: 15,
                      color: unlocked ? const Color(0xFF18A558) : theme.accent,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF18A558),
              size: 30,
            )
          else
            SizedBox(
              width: 88,
              height: 42,
              child: FilledButton.tonal(
                key: Key('theme_action_button'),
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(88, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                child: Text(unlocked ? 'Activer' : 'Acheter'),
              ),
            ),
        ],
      ),
    );
  }
}
