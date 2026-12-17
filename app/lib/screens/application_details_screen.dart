import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';
import 'application_form_screen.dart';
import 'offer_detail_screen.dart';

class ApplicationDetailsScreen extends StatelessWidget {
  const ApplicationDetailsScreen({super.key, required this.applicationId});

  final String applicationId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final application = state.applicationById(applicationId);
    if (application == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Candidature')),
        body: const EmptyState(
          icon: Icons.work_off_outlined,
          title: 'Candidature introuvable',
          message: 'Cette candidature a peut-être été supprimée.',
        ),
      );
    }
    final offer = state.offerById(application.offerId);
    if (offer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Candidature')),
        body: const EmptyState(
          icon: Icons.work_off_outlined,
          title: 'Offre introuvable',
          message: 'L’offre associée n’est plus disponible.',
        ),
      );
    }
    final company = state.companyByName(offer.company);
    final daysWaiting = DateTime.now().difference(application.date).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi de candidature'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ApplicationFormScreen(applicationId: application.id),
                  ),
                );
              } else if (value == 'delete') {
                final confirmed = await confirmAction(
                  context,
                  title: 'Supprimer la candidature ?',
                  message: 'Cette suppression est définitive.',
                  confirmLabel: 'Supprimer',
                );
                if (confirmed && context.mounted) {
                  state.deleteApplication(application.id);
                  Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Modifier'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline_rounded),
                  title: Text('Supprimer'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (company != null)
                        CompanyLogo(company: company, size: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.title,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              offer.company,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  StatusBadge(status: application.status, expanded: true),
                  const SizedBox(height: 10),
                  Text(application.status.description),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      MetadataItem(
                        icon: Icons.calendar_today_outlined,
                        label: 'Envoyée le ${_date(application.date)}',
                      ),
                      MetadataItem(
                        icon: Icons.hourglass_bottom_rounded,
                        label: '$daysWaiting j de suivi',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeading(title: 'Informations de l’offre'),
          Card(
            child: Column(
              children: [
                _InfoRow(label: 'Référence', value: application.id),
                _InfoRow(label: 'Domaine', value: offer.domain),
                _InfoRow(label: 'Durée', value: '${offer.durationMonths} mois'),
                _InfoRow(label: 'Lieu', value: offer.location),
                _InfoRow(
                  label: 'Dernière mise à jour',
                  value: _date(application.updatedAt),
                ),
                if (application.followUpDate != null)
                  _InfoRow(
                    label: 'Rappel de suivi',
                    value: _date(application.followUpDate!),
                  ),
                if (application.interviewDate != null)
                  _InfoRow(
                    label: 'Entretien',
                    value: _date(application.interviewDate!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeading(title: 'Historique du recrutement'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
              child: Column(
                children: application.history
                    .map(
                      (event) => _TimelineItem(
                        event: event,
                        isLast: event == application.history.last,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SectionHeading(
            title: application.status == ApplicationStatus.entretien
                ? 'Préparation et notes'
                : 'Notes personnelles',
            actionLabel: 'Modifier',
            onAction: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ApplicationFormScreen(applicationId: application.id),
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                application.notes.isEmpty
                    ? 'Aucune note enregistrée.'
                    : application.notes,
                style: const TextStyle(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _NextAction(status: application.status),
          if (state.canTransition(
            application.status,
            ApplicationStatus.entretien,
          )) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _advanceToInterview(context, state, application),
              icon: const Icon(Icons.event_available_rounded),
              label: const Text('Passer à l’entretien'),
            ),
          ],
          if (state.canTransition(
                application.status,
                ApplicationStatus.acceptee,
              ) &&
              state.canTransition(
                application.status,
                ApplicationStatus.refusee,
              )) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.success),
              onPressed: () => _updateStatus(
                context,
                state,
                application,
                ApplicationStatus.acceptee,
              ),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Marquer comme acceptée'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () => _updateStatus(
                context,
                state,
                application,
                ApplicationStatus.refusee,
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Marquer comme refusée'),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OfferDetailScreen(offerId: offer.id),
              ),
            ),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Consulter l’offre originale'),
          ),
        ],
      ),
    );
  }

  Future<void> _advanceToInterview(
    BuildContext context,
    AppState state,
    InternshipApplication application,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      helpText: 'Date de l’entretien (facultative)',
    );
    if (!context.mounted) return;
    final error = state.updateApplication(
      application.id,
      ApplicationStatus.entretien,
      application.notes,
      interviewDate: date,
    );
    _showResult(context, error, 'Statut mis à jour : entretien');
  }

  void _updateStatus(
    BuildContext context,
    AppState state,
    InternshipApplication application,
    ApplicationStatus status,
  ) {
    final error = state.updateApplication(
      application.id,
      status,
      application.notes,
    );
    _showResult(context, error, 'Statut mis à jour : ${status.label}');
  }

  void _showResult(BuildContext context, String? error, String success) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? success)));
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event, required this.isLast});

  final ApplicationHistoryEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = switch (event.status) {
      ApplicationStatus.envoyee => AppColors.info,
      ApplicationStatus.entretien => AppColors.warning,
      ApplicationStatus.acceptee => AppColors.success,
      ApplicationStatus.refusee => AppColors.error,
    };
    final icon = switch (event.status) {
      ApplicationStatus.envoyee => Icons.send_rounded,
      ApplicationStatus.entretien => Icons.event_available_rounded,
      ApplicationStatus.acceptee => Icons.check_circle_rounded,
      ApplicationStatus.refusee => Icons.cancel_rounded,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Icon(icon, size: 19, color: color),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.status == ApplicationStatus.envoyee
                        ? 'Candidature envoyée'
                        : 'Statut : ${event.status.label.toLowerCase()}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _date(event.date),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                  if (event.notes.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      event.notes,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _NextAction extends StatelessWidget {
  const _NextAction({required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, title, description) = switch (status) {
      ApplicationStatus.envoyee => (
        Icons.mark_email_unread_outlined,
        'En attente de réponse',
        'Vous pouvez planifier un rappel pour relancer l’entreprise.',
      ),
      ApplicationStatus.entretien => (
        Icons.event_note_outlined,
        'Préparez votre entretien',
        'Relisez l’offre et ajoutez vos notes de préparation.',
      ),
      ApplicationStatus.acceptee => (
        Icons.celebration_outlined,
        'Prochaines étapes',
        'Notez les informations importantes pour votre arrivée.',
      ),
      ApplicationStatus.refusee => (
        Icons.explore_outlined,
        'Poursuivez votre recherche',
        'Explorez d’autres opportunités adaptées à votre profil.',
      ),
    };
    return Card(
      color: const Color(0xFFF0F3F7),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(description),
      ),
    );
  }
}
