import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.applications.length;
    final sent = state.countApplications(ApplicationStatus.envoyee);
    final interviews = state.countApplications(ApplicationStatus.entretien);
    final accepted = state.countApplications(ApplicationStatus.acceptee);
    final rejected = state.countApplications(ApplicationStatus.refusee);
    final applicationsWithInterview = state.applications
        .where(
          (application) => application.history.any(
            (event) => event.status == ApplicationStatus.entretien,
          ),
        )
        .length;
    final interviewRate = all == 0 ? 0.0 : applicationsWithInterview / all;
    final acceptedRate = all == 0 ? 0.0 : accepted / all;
    final months = List.generate(6, (index) {
      final date = DateTime.now();
      final month = DateTime(date.year, date.month - (5 - index));
      final count = state.applications
          .where(
            (application) =>
                application.date.year == month.year &&
                application.date.month == month.month,
          )
          .length;
      return (month, count);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Analyses')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Votre parcours en chiffres',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.25,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              StatCard(
                label: 'Total',
                value: all,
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
                label: 'Refusées',
                value: rejected,
                icon: Icons.cancel_outlined,
                color: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(title: 'Taux de progression'),
                  const SizedBox(height: 14),
                  _RateRow(
                    label: 'Accès à un entretien',
                    value: interviewRate,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 16),
                  _RateRow(
                    label: 'Acceptation',
                    value: acceptedRate,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Calculé sur l’ensemble de vos candidatures enregistrées.',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(title: 'Répartition des statuts'),
                  const SizedBox(height: 8),
                  _StatusCount(
                    status: ApplicationStatus.envoyee,
                    count: sent,
                    total: all,
                  ),
                  _StatusCount(
                    status: ApplicationStatus.entretien,
                    count: interviews,
                    total: all,
                  ),
                  _StatusCount(
                    status: ApplicationStatus.acceptee,
                    count: accepted,
                    total: all,
                  ),
                  _StatusCount(
                    status: ApplicationStatus.refusee,
                    count: rejected,
                    total: all,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(title: 'Activité · 6 derniers mois'),
                  const SizedBox(height: 18),
                  SizedBox(height: 150, child: _MonthlyChart(months: months)),
                  if (all == 0) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Vos candidatures apparaîtront ici au fur et à mesure.',
                      style: TextStyle(color: AppColors.secondaryText),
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
}

class _RateRow extends StatelessWidget {
  const _RateRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(
              '${(value * 100).round()}%',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: value.clamp(0.0, 1.0).toDouble(),
          color: color,
          backgroundColor: const Color(0xFFE9EDF2),
          minHeight: 7,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }
}

class _StatusCount extends StatelessWidget {
  const _StatusCount({
    required this.status,
    required this.count,
    required this.total,
  });

  final ApplicationStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ApplicationStatus.envoyee => AppColors.info,
      ApplicationStatus.entretien => AppColors.warning,
      ApplicationStatus.acceptee => AppColors.success,
      ApplicationStatus.refusee => AppColors.error,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          StatusBadge(status: status),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : count / total,
                color: color,
                backgroundColor: const Color(0xFFE9EDF2),
                minHeight: 7,
              ),
            ),
          ),
          SizedBox(width: 36, child: Text('$count', textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.months});

  final List<(DateTime, int)> months;

  @override
  Widget build(BuildContext context) {
    final maxCount = months.fold<int>(
      0,
      (max, item) => item.$2 > max ? item.$2 : max,
    );
    const labels = [
      'jan',
      'fév',
      'mar',
      'avr',
      'mai',
      'juin',
      'jul',
      'aoû',
      'sep',
      'oct',
      'nov',
      'déc',
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: months.map((item) {
        final height = maxCount == 0 ? 4.0 : 90 * item.$2 / maxCount;
        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${item.$2}',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 5),
              Container(
                width: 20,
                height: height,
                decoration: BoxDecoration(
                  color: item.$2 == 0
                      ? const Color(0xFFE9EDF2)
                      : AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                labels[item.$1.month - 1],
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.secondaryText),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
