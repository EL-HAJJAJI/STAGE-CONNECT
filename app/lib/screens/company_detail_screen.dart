import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';
import '../widgets/offer_card.dart';

class CompanyDetailScreen extends StatelessWidget {
  const CompanyDetailScreen({super.key, required this.companyName});

  final String companyName;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final company = state.companyByName(companyName);
    if (company == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Entreprise')),
        body: const EmptyState(
          icon: Icons.business_outlined,
          title: 'Entreprise introuvable',
          message: 'Aucune information disponible pour cette entreprise.',
        ),
      );
    }
    final opportunities = state.offers
        .where((offer) => offer.company == company.name)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil entreprise')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CompanyLogo(company: company, size: 76),
                  const SizedBox(height: 14),
                  Text(
                    company.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    company.tagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      Chip(label: Text(company.industry)),
                      Chip(
                        avatar: const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                        ),
                        label: Text(company.location),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Entreprise fictive de démonstration',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'À propos'),
          Text(
            company.description,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Informations'),
          Card(
            child: Column(
              children: [
                _CompanyInfoRow(
                  label: 'Secteur',
                  value: company.industry,
                  icon: Icons.category_outlined,
                ),
                const Divider(height: 1, indent: 54),
                _CompanyInfoRow(
                  label: 'Taille',
                  value: company.size,
                  icon: Icons.groups_outlined,
                ),
                const Divider(height: 1, indent: 54),
                _CompanyInfoRow(
                  label: 'Implantation',
                  value: company.location,
                  icon: Icons.location_city_outlined,
                ),
                const Divider(height: 1, indent: 54),
                _CompanyInfoRow(
                  label: 'Création',
                  value: '${company.foundedYear}',
                  icon: Icons.calendar_month_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Site officiel'),
              subtitle: Text(
                company.website ?? 'Aucune adresse officielle fournie',
              ),
              enabled: company.website != null,
            ),
          ),
          const SizedBox(height: 20),
          SectionHeading(
            title: 'Opportunités disponibles',
            actionLabel: '${opportunities.length}',
          ),
          if (opportunities.isEmpty)
            const EmptyState(
              icon: Icons.work_outline_rounded,
              title: 'Aucune offre disponible',
              message: 'Revenez consulter les nouvelles opportunités.',
            )
          else
            ...opportunities.map((offer) => OfferCard(offer: offer)),
        ],
      ),
    );
  }
}

class _CompanyInfoRow extends StatelessWidget {
  const _CompanyInfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.secondaryText),
      ),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
