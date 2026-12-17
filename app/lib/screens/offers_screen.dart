import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';
import '../widgets/offer_card.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<AppState>().search,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final offers = state.filteredOffers;

    return SafeArea(
      child: Column(
        children: [
          PageHeading(
            title: 'Explorer',
            subtitle: 'Trouvez le prochain stage qui vous correspond.',
            trailing: IconButton(
              tooltip: 'Trier les offres',
              onPressed: () => _showSortMenu(context, state),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: state.setSearch,
                    decoration: InputDecoration(
                      hintText: 'Intitulé, entreprise ou lieu...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: state.search.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Effacer la recherche',
                              onPressed: () {
                                _searchController.clear();
                                state.setSearch('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Badge(
                  isLabelVisible: state.activeOfferFilterCount > 0,
                  label: Text('${state.activeOfferFilterCount}'),
                  child: IconButton.filledTonal(
                    tooltip: 'Filtres',
                    onPressed: () => _showFilters(context, state),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          if (state.activeOfferFilterCount > 0)
            SizedBox(
              height: 40,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: [
                  ...state.selectedDomains.map((value) => _activeChip(value)),
                  ...state.selectedLocations.map((value) => _activeChip(value)),
                  ...state.selectedModes.map((value) => _activeChip(value)),
                  ...state.selectedTypes.map((value) => _activeChip(value)),
                  if (state.durationRange != null)
                    _activeChip(_durationLabel(state.durationRange!)),
                  if (state.publicationRange != null)
                    _activeChip(_publicationLabel(state.publicationRange!)),
                  TextButton(
                    onPressed: state.clearOfferFilters,
                    child: const Text('Effacer'),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${offers.length} opportunité${offers.length == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: offers.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Aucune offre trouvée',
                    message: 'Essayez de modifier votre recherche ou d’effacer certains filtres.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: offers.length,
                    itemBuilder: (context, index) =>
                        OfferCard(offer: offers[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _activeChip(String label) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: Chip(visualDensity: VisualDensity.compact, label: Text(label)),
  );

  Future<void> _showFilters(BuildContext context, AppState state) async {
    final domains = Set<String>.of(state.selectedDomains);
    final locations = Set<String>.of(state.selectedLocations);
    final modes = Set<String>.of(state.selectedModes);
    final types = Set<String>.of(state.selectedTypes);
    String? duration = state.durationRange;
    String? publication = state.publicationRange;
    OfferSort sort = state.offerSort;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: FractionallySizedBox(
            heightFactor: .88,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Filtres',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setSheetState(() {
                          domains.clear();
                          locations.clear();
                          modes.clear();
                          types.clear();
                          duration = null;
                          publication = null;
                          sort = OfferSort.recent;
                        }),
                        child: const Text('Tout effacer'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _filterSection(
                        context,
                        'Domaine',
                        state.domains,
                        domains,
                        setSheetState,
                      ),
                      _filterSection(
                        context,
                        'Ville',
                        state.locations,
                        locations,
                        setSheetState,
                      ),
                      _filterSection(
                        context,
                        'Mode de travail',
                        state.workModes,
                        modes,
                        setSheetState,
                      ),
                      _filterSection(
                        context,
                        'Type de stage',
                        state.types,
                        types,
                        setSheetState,
                      ),
                      _singleChoiceSection(
                        context,
                        title: 'Durée',
                        choices: const {
                          'under2': 'Moins de 2 mois',
                          '2to3': '2–3 mois',
                          '3to4': '3–4 mois',
                          '4to6': '4–6 mois',
                          'over6': 'Plus de 6 mois',
                        },
                        selected: duration,
                        onSelected: (value) =>
                            setSheetState(() => duration = value),
                      ),
                      _singleChoiceSection(
                        context,
                        title: 'Date de publication',
                        choices: const {
                          'today': 'Aujourd’hui',
                          'week': '7 derniers jours',
                          'month': '30 derniers jours',
                        },
                        selected: publication,
                        onSelected: (value) =>
                            setSheetState(() => publication = value),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<OfferSort>(
                        initialValue: sort,
                        decoration: const InputDecoration(
                          labelText: 'Trier par',
                        ),
                        items: OfferSort.values
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(_sortLabel(value)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setSheetState(() => sort = value);
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        state.clearOfferFilters();
                        for (final value in domains) {
                          state.toggleDomain(value);
                        }
                        for (final value in locations) {
                          state.toggleLocation(value);
                        }
                        for (final value in modes) {
                          state.toggleMode(value);
                        }
                        for (final value in types) {
                          state.toggleType(value);
                        }
                        state.setDurationRange(duration);
                        state.setPublicationRange(publication);
                        state.setOfferSort(sort);
                        Navigator.pop(sheetContext);
                      },
                      child: Text('Afficher les offres'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterSection(
    BuildContext context,
    String title,
    List<String> options,
    Set<String> selected,
    StateSetter setSheetState,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(title: title),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: options
                .map(
                  (option) => FilterChip(
                    label: Text(option),
                    selected: selected.contains(option),
                    onSelected: (value) => setSheetState(() {
                      if (value) {
                        selected.add(option);
                      } else {
                        selected.remove(option);
                      }
                    }),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _singleChoiceSection(
    BuildContext context, {
    required String title,
    required Map<String, String> choices,
    required String? selected,
    required ValueChanged<String?> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(title: title),
        Wrap(
          spacing: 8,
          children: choices.entries
              .map(
                (choice) => ChoiceChip(
                  label: Text(choice.value),
                  selected: selected == choice.key,
                  onSelected: (value) => onSelected(value ? choice.key : null),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  void _showSortMenu(BuildContext context, AppState state) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: OfferSort.values
              .map(
                (sort) => ListTile(
                  title: Text(_sortLabel(sort)),
                  trailing: state.offerSort == sort
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    state.setOfferSort(sort);
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  String _sortLabel(OfferSort sort) => switch (sort) {
    OfferSort.recent => 'Plus récentes',
    OfferSort.oldest => 'Plus anciennes',
    OfferSort.shortest => 'Durée la plus courte',
    OfferSort.longest => 'Durée la plus longue',
    OfferSort.alphabetical => 'Ordre alphabétique',
  };

  String _durationLabel(String value) => const {
    'under2': '< 2 mois',
    '2to3': '2–3 mois',
    '3to4': '3–4 mois',
    '4to6': '4–6 mois',
    'over6': '> 6 mois',
  }[value]!;

  String _publicationLabel(String value) => const {
    'today': 'Aujourd’hui',
    'week': '7 derniers jours',
    'month': '30 derniers jours',
  }[value]!;
}
