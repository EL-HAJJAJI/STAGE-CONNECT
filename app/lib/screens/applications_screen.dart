import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../providers/app_state.dart';
import '../widgets/applications/application_card.dart';
import '../widgets/common/common_widgets.dart';
import 'application_details_screen.dart';
import 'application_form_screen.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final applications = state.visibleApplications;
    const filters = <ApplicationStatus?>[
      null,
      ApplicationStatus.envoyee,
      ApplicationStatus.entretien,
      ApplicationStatus.acceptee,
      ApplicationStatus.refusee,
    ];

    return SafeArea(
      child: Column(
        children: [
          PageHeading(
            title: 'Mes candidatures',
            subtitle: 'Suivez chaque étape de votre parcours.',
            trailing: IconButton(
              tooltip: 'Trier',
              onPressed: () => _showSort(context, state),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = filters[index];
                final selected = state.applicationStatusFilter == status;
                final label = status?.label ?? 'Toutes';
                return ChoiceChip(
                  label: Text('$label (${state.countApplications(status)})'),
                  selected: selected,
                  onSelected: (_) => state.setApplicationStatusFilter(status),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: applications.isEmpty
                ? EmptyState(
                    icon: Icons.work_outline_rounded,
                    title: state.applications.isEmpty
                        ? 'Aucune candidature'
                        : 'Aucun résultat',
                    message: state.applications.isEmpty
                        ? 'Ajoutez une candidature à partir d’une offre pour suivre son évolution.'
                        : 'Aucune candidature ne correspond à ce statut.',
                    actionLabel: state.applications.isEmpty
                        ? 'Créer une candidature'
                        : null,
                    onAction: state.applications.isEmpty
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ApplicationFormScreen(),
                            ),
                          )
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: applications.length,
                    itemBuilder: (context, index) {
                      final application = applications[index];
                      final offer = state.offerById(application.offerId);
                      final company = offer == null
                          ? null
                          : state.companyByName(offer.company);
                      if (offer == null || company == null) {
                        return const SizedBox.shrink();
                      }
                      return ApplicationCard(
                        application: application,
                        offer: offer,
                        company: company,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ApplicationDetailsScreen(
                              applicationId: application.id,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (state.applications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ApplicationFormScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ajouter une candidature'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showSort(BuildContext context, AppState state) {
    const labels = {
      ApplicationSort.newest: 'Plus récentes',
      ApplicationSort.oldest: 'Plus anciennes',
      ApplicationSort.recentlyUpdated: 'Dernière mise à jour',
      ApplicationSort.company: 'Entreprise',
      ApplicationSort.status: 'Statut',
    };
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ApplicationSort.values
              .map(
                (sort) => ListTile(
                  title: Text(labels[sort]!),
                  trailing: state.applicationSort == sort
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    state.setApplicationSort(sort);
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
