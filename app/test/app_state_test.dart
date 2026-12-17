import 'package:flutter_test/flutter_test.dart';

import 'package:app/models/application.dart';
import 'package:app/providers/app_state.dart';

void main() {
  test('domain filter returns matching offers', () {
    final state = AppState();

    state.toggleDomain('Mobile');

    expect(state.filteredOffers, isNotEmpty);
    expect(
      state.filteredOffers.every((offer) => offer.domain == 'Mobile'),
      isTrue,
    );
  });

  test('search includes offer locations', () {
    final state = AppState();

    state.setSearch('berkane');

    expect(state.filteredOffers, hasLength(1));
    expect(state.filteredOffers.single.location, 'Berkane');
  });

  test('application requires an existing offer', () {
    final state = AppState();

    expect(
      state.createApplication(offerId: 'missing', notes: ''),
      'Veuillez sélectionner une offre existante.',
    );
    expect(state.applications, isEmpty);
  });

  test('application submission date cannot be in the future', () {
    final state = AppState();

    expect(
      state.createApplication(
        offerId: 'off-1',
        notes: '',
        submittedAt: DateTime.now().add(const Duration(days: 1)),
      ),
      'La date d’envoi ne peut pas être dans le futur.',
    );
    expect(state.applications, isEmpty);
  });

  test('an offer cannot have two active applications', () {
    final state = AppState();

    expect(
      state.createApplication(offerId: 'off-1', notes: 'Première candidature'),
      isNull,
    );
    expect(
      state.createApplication(offerId: 'off-1', notes: 'Deuxième candidature'),
      'Une candidature active existe déjà pour cette offre.',
    );
  });

  test('application follows the allowed status transitions', () {
    final state = AppState();

    state.createApplication(offerId: 'off-2', notes: 'PFE');
    final applicationId = state.applications.first.id;

    expect(
      state.updateApplication(
        applicationId,
        ApplicationStatus.entretien,
        'Entretien prévu',
      ),
      isNull,
    );
    expect(state.applications.first.status, ApplicationStatus.entretien);

    expect(
      state.updateApplication(
        applicationId,
        ApplicationStatus.acceptee,
        'Candidature acceptée',
      ),
      isNull,
    );
    expect(state.applications.first.status, ApplicationStatus.acceptee);
    expect(
      state.updateApplication(
        applicationId,
        ApplicationStatus.refusee,
        'Transition interdite après acceptation',
      ),
      'Transition de statut non autorisée.',
    );
    expect(state.applications.first.history, hasLength(3));
    expect(
      state.createApplication(offerId: 'off-2', notes: 'Nouvelle tentative'),
      isNull,
    );
  });
}
