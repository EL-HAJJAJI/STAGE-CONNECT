import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../models/internship_offer.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';
import '../widgets/offer_card.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final applications = state.applications;
    final recentOffers = [...state.offers]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    final deadlines =
        state.offers
            .where(
              (offer) =>
                  offer.deadline != null &&
                  offer.deadline!.isAfter(DateTime.now()),
            )
            .toList()
          ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    final sent = state.countApplications(ApplicationStatus.envoyee);
    final interviews = state.countApplications(ApplicationStatus.entretien);
    final accepted = state.countApplications(ApplicationStatus.acceptee);
    final pending = sent + interviews;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 18),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'StageConnect',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          'Espace étudiant',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => _showNotifications(context, deadlines),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    ),
                    child: const CircleAvatar(
                      radius: 19,
                      backgroundColor: Color(0xFFE9EEF4),
                      child: Text(
                        'H',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, Hatim',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Faisons avancer votre parcours professionnel.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeading(title: 'Vue d’ensemble'),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.25,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  StatCard(
                    label: 'Candidatures',
                    value: applications.length,
                    icon: Icons.send_outlined,
                    color: AppColors.info,
                  ),
                  StatCard(
                    label: 'Entretiens',
                    value: interviews,
                    icon: Icons.event_available_outlined,
                    color: AppColors.warning,
                  ),
                  StatCard(
                    label: 'Acceptées',
                    value: accepted,
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                  ),
                  StatCard(
                    label: 'En attente',
                    value: pending,
                    icon: Icons.hourglass_bottom_rounded,
                    color: AppColors.secondary,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  const Expanded(child: SectionHeading(title: 'Accès rapide')),
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnalyticsScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.analytics_outlined, size: 18),
                    label: const Text('Analyses'),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.explore_outlined,
                      label: 'Explorer les offres',
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.work_outline_rounded,
                      label: 'Suivre mes dossiers',
                      onTap: () => onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.bookmark_border_rounded,
                      label: 'Mes favoris',
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: const SliverToBoxAdapter(
              child: SectionHeading(title: 'Progression des candidatures'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _ApplicationProgress(
                sent: sent,
                interviews: interviews,
                accepted: accepted,
                rejected: state.countApplications(ApplicationStatus.refusee),
                onTap: () => onNavigate(2),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: SectionHeading(
                title: 'Opportunités récentes',
                actionLabel: 'Tout voir',
                onAction: () => onNavigate(1),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => OfferCard(offer: recentOffers[index]),
                childCount: recentOffers.length > 3 ? 3 : recentOffers.length,
              ),
            ),
          ),
          if (state.remindersEnabled) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              sliver: const SliverToBoxAdapter(
                child: SectionHeading(title: 'Dates limites à venir'),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverToBoxAdapter(
                child: deadlines.isEmpty
                    ? const Text('Aucune date limite à venir.')
                    : Column(
                        children: deadlines.take(3).map((offer) {
                          final remaining = offer.deadline!
                              .difference(DateTime.now())
                              .inDays;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(
                                Icons.calendar_month_outlined,
                                color: AppColors.warning,
                              ),
                              title: Text(
                                offer.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(offer.company),
                              trailing: Text(
                                remaining == 0 ? 'Aujourd’hui' : '$remaining j',
                                style: const TextStyle(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showNotifications(
    BuildContext context,
    List<InternshipOffer> deadlines,
  ) {
    final enabled = context.read<AppState>().remindersEnabled;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rappels StageConnect'),
        content: Text(
          !enabled
              ? 'Les rappels sont désactivés dans les paramètres.'
              : deadlines.isEmpty
              ? 'Aucune échéance proche pour le moment.'
              : 'Vous avez ${deadlines.length} échéance${deadlines.length == 1 ? '' : 's'} à venir. Consultez la section « Dates limites à venir ».',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationProgress extends StatelessWidget {
  const _ApplicationProgress({
    required this.sent,
    required this.interviews,
    required this.accepted,
    required this.rejected,
    required this.onTap,
  });

  final int sent;
  final int interviews;
  final int accepted;
  final int rejected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = sent + interviews + accepted + rejected;
    final segments = [
      (sent, AppColors.info),
      (interviews, AppColors.warning),
      (accepted, AppColors.success),
      (rejected, AppColors.error),
    ];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Répartition des statuts',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text('$total au total'),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 9,
                  child: Row(
                    children: segments.map((segment) {
                      return Expanded(
                        flex: total == 0 ? 1 : segment.$1,
                        child: Container(
                          color: segment.$1 == 0
                              ? const Color(0xFFE9EDF2)
                              : segment.$2,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _Legend(color: AppColors.info, label: 'Envoyées $sent'),
                  _Legend(
                    color: AppColors.warning,
                    label: 'Entretiens $interviews',
                  ),
                  _Legend(
                    color: AppColors.success,
                    label: 'Acceptées $accepted',
                  ),
                  _Legend(color: AppColors.error, label: 'Refusées $rejected'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
