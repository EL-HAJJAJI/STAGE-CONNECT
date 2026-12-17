import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import 'analytics_screen.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFE9EEF4),
                    child: Text(
                      'H',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hatim',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Étudiant ingénieur · ENIAD Berkane',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'Préférences'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Paramètres'),
                  subtitle: const Text('Rappels et gestion des données'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.analytics_outlined),
                  title: const Text('Mes statistiques'),
                  subtitle: Text(
                    '${state.applications.length} candidatures suivies',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'À propos'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'StageConnect est une application de démonstration. Les entreprises et offres présentées sont fictives. Les données restent sur cet appareil pendant la session et aucun CV ou dossier n’est transmis.',
                style: TextStyle(height: 1.5, color: AppColors.secondaryText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          SwitchListTile(
            value: state.remindersEnabled,
            onChanged: state.setRemindersEnabled,
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('Rappels d’échéances'),
            subtitle: const Text(
              'Afficher les dates limites dans le tableau de bord.',
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('Stockage local'),
            subtitle: const Text(
              'Les données sont conservées en mémoire et réinitialisées à la fermeture de l’application.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Confidentialité'),
            subtitle: const Text(
              'Aucun fichier personnel ni CV n’est envoyé à un serveur.',
            ),
          ),
        ],
      ),
    );
  }
}
