import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../widgets/common/common_widgets.dart';
import '../widgets/offer_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _domain = 'Tous';
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<AppState>().favoriteSearch,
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
    final favorites = state.favoriteOffers
        .where((offer) => _domain == 'Tous' || offer.domain == _domain)
        .toList();
    final domains = ['Tous', ...state.domains];

    return SafeArea(
      child: Column(
        children: [
          PageHeading(
            title: 'Mes favoris',
            subtitle:
                '${state.favoriteOffers.length} opportunité${state.favoriteOffers.length == 1 ? '' : 's'} enregistrée${state.favoriteOffers.length == 1 ? '' : 's'}',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: state.setFavoriteSearch,
              decoration: InputDecoration(
                hintText: 'Rechercher dans les favoris...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: state.favoriteSearch.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          state.setFavoriteSearch('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: domains.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final value = domains[index];
                return ChoiceChip(
                  label: Text(value),
                  selected: value == _domain,
                  onSelected: (_) => setState(() => _domain = value),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: favorites.isEmpty
                ? EmptyState(
                    icon: state.favoriteOffers.isEmpty
                        ? Icons.bookmark_border_rounded
                        : Icons.search_off_rounded,
                    title: state.favoriteOffers.isEmpty
                        ? 'Aucun favori pour le moment'
                        : 'Aucun résultat',
                    message: state.favoriteOffers.isEmpty
                        ? 'Enregistrez une offre avec le signet pour la retrouver ici.'
                        : 'Essayez un autre mot-clé ou domaine.',
                    actionLabel: state.favoriteOffers.isEmpty
                        ? 'Explorer les offres'
                        : null,
                    onAction: widget.onExplore,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) =>
                        OfferCard(offer: favorites[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
