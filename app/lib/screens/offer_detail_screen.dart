import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/company.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';
import 'application_form_screen.dart';
import 'company_detail_screen.dart';

class OfferDetailScreen extends StatelessWidget {
  const OfferDetailScreen({super.key, required this.offerId});

  final String offerId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final offer = state.offerById(offerId);
    if (offer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Offre')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Offre introuvable',
          message: 'Cette offre n’est plus disponible.',
        ),
      );
    }

    final company =
        state.companyByName(offer.company) ??
        Company(
          name: offer.company,
          industry: offer.domain,
          location: offer.location,
          tagline: '',
          description: '',
          size: 'Non renseigné',
          foundedYear: 0,
        );
    final isFavorite = state.isFavorite(offer.id);
    final activeApplication = state.hasActiveApplication(offer.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l’offre'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () => state.toggleFavorite(offer.id),
            icon: Icon(
              isFavorite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isFavorite ? AppColors.primary : null,
            ),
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
                      CompanyLogo(company: company, size: 56),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CompanyDetailScreen(
                                    companyName: company.name,
                                  ),
                                ),
                              ),
                              child: Text(
                                company.name,
                                style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 14,
                    runSpacing: 10,
                    children: [
                      MetadataItem(
                        icon: Icons.location_on_outlined,
                        label: offer.location,
                      ),
                      MetadataItem(
                        icon: Icons.schedule_rounded,
                        label: '${offer.durationMonths} mois',
                      ),
                      MetadataItem(
                        icon: Icons.work_outline_rounded,
                        label: offer.type,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading(title: 'Informations clés'),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.category_outlined,
                  label: 'Domaine',
                  value: offer.domain,
                ),
                const Divider(height: 1, indent: 54),
                _InfoRow(
                  icon: Icons.home_work_outlined,
                  label: 'Mode de travail',
                  value: offer.workMode,
                ),
                const Divider(height: 1, indent: 54),
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: 'Publié le',
                  value: _formatDate(offer.publishedAt),
                ),
                if (offer.deadline != null) ...[
                  const Divider(height: 1, indent: 54),
                  _InfoRow(
                    icon: Icons.event_busy_outlined,
                    label: 'Date limite',
                    value: _formatDate(offer.deadline!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'À propos du stage'),
          Text(
            offer.description,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 18),
          const SectionHeading(title: 'Missions'),
          ...offer.responsibilities.map((item) => _BulletItem(text: item)),
          const SizedBox(height: 18),
          const SectionHeading(title: 'Compétences recherchées'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: offer.skills
                .map((skill) => Chip(label: Text(skill)))
                .toList(),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Entreprise'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CompanyLogo(company: company),
              title: Text(
                company.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${company.industry} · ${company.location}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CompanyDetailScreen(companyName: company.name),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton.icon(
            onPressed: activeApplication
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ApplicationFormScreen(initialOfferId: offer.id),
                    ),
                  ),
            icon: Icon(
              activeApplication ? Icons.check_rounded : Icons.send_rounded,
            ),
            label: Text(
              activeApplication
                  ? 'Candidature déjà en cours'
                  : 'Postuler à cette offre',
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.secondary),
          const SizedBox(width: 12),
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

class _BulletItem extends StatelessWidget {
  const _BulletItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6, color: AppColors.accent),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
