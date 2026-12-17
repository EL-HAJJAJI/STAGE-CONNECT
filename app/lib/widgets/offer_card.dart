import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/company.dart';
import '../models/internship_offer.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../screens/offer_detail_screen.dart';
import 'common/common_widgets.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer});

  final InternshipOffer offer;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final favorite = appState.isFavorite(offer.id);
    final company =
        appState.companyByName(offer.company) ??
        Company(
          name: offer.company,
          industry: offer.domain,
          location: offer.location,
          tagline: '',
          description: '',
          size: 'Non renseigné',
          foundedYear: 0,
        );
    final daysLeft = offer.deadline?.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OfferDetailScreen(offerId: offer.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CompanyLogo(company: company),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          offer.domain,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: favorite
                        ? 'Retirer des favoris'
                        : 'Ajouter aux favoris',
                    onPressed: () => appState.toggleFavorite(offer.id),
                    icon: Icon(
                      favorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: favorite
                          ? AppColors.primary
                          : AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                offer.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                offer.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.secondaryText, height: 1.4),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 8,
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Publié le ${_date(offer.publishedAt)}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.secondaryText),
                    ),
                  ),
                  if (daysLeft != null && daysLeft >= 0)
                    Text(
                      daysLeft == 0
                          ? 'Dernier jour'
                          : 'Clôture dans $daysLeft j',
                      style: TextStyle(
                        color: daysLeft <= 7
                            ? AppColors.warning
                            : AppColors.secondaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Voir l’offre  →',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
