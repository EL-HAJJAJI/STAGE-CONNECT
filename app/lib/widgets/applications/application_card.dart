import 'package:flutter/material.dart';

import '../../models/application.dart';
import '../../models/company.dart';
import '../../models/internship_offer.dart';
import '../../theme/app_colors.dart';
import '../common/common_widgets.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.offer,
    required this.company,
    required this.onTap,
  });

  final InternshipApplication application;
  final InternshipOffer offer;
  final Company company;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nextAction = switch (application.status) {
      ApplicationStatus.envoyee => 'En attente de réponse',
      ApplicationStatus.entretien => 'Préparer l’entretien',
      ApplicationStatus.acceptee => 'Consulter les prochaines étapes',
      ApplicationStatus.refusee => 'Explorer de nouvelles offres',
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CompanyLogo(company: company, size: 42),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          company.name,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusBadge(status: application.status),
                ],
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 14,
                runSpacing: 7,
                children: [
                  MetadataItem(
                    icon: Icons.calendar_today_outlined,
                    label: 'Envoyée ${_formatDate(application.date)}',
                  ),
                  MetadataItem(
                    icon: Icons.schedule_rounded,
                    label: 'Mise à jour ${_formatDate(application.updatedAt)}',
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        nextAction,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: AppColors.secondaryText,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
