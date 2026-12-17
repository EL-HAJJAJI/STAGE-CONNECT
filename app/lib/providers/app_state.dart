import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../models/application.dart';
import '../models/company.dart';
import '../models/favorite.dart';
import '../models/internship_offer.dart';

enum OfferSort { recent, oldest, shortest, longest, alphabetical }

enum ApplicationSort { newest, oldest, recentlyUpdated, company, status }

class AppState extends ChangeNotifier {
  final List<InternshipOffer> offers = List.of(demoOffers);
  final List<Favorite> _favorites = [];
  final List<InternshipApplication> applications = [];
  final Set<String> selectedDomains = {};
  final Set<String> selectedTypes = {};
  final Set<String> selectedModes = {};
  final Set<String> selectedLocations = {};

  String search = '';
  String favoriteSearch = '';
  String? durationRange;
  String? publicationRange;
  OfferSort offerSort = OfferSort.recent;
  ApplicationStatus? applicationStatusFilter;
  ApplicationSort applicationSort = ApplicationSort.newest;
  bool remindersEnabled = true;
  int _applicationSequence = 0;

  List<String> get domains =>
      offers.map((offer) => offer.domain).toSet().toList()..sort();

  List<String> get types =>
      offers.map((offer) => offer.type).toSet().toList()..sort();

  List<String> get locations =>
      offers.map((offer) => offer.location).toSet().toList()..sort();

  List<String> get workModes =>
      offers.map((offer) => offer.workMode).toSet().toList()..sort();

  int get activeOfferFilterCount =>
      selectedDomains.length +
      selectedTypes.length +
      selectedModes.length +
      selectedLocations.length +
      (durationRange == null ? 0 : 1) +
      (publicationRange == null ? 0 : 1);

  bool isFavorite(String offerId) =>
      _favorites.any((favorite) => favorite.offerId == offerId);

  void toggleFavorite(String offerId) {
    final index = _favorites.indexWhere(
      (favorite) => favorite.offerId == offerId,
    );
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(Favorite(offerId: offerId));
    }
    notifyListeners();
  }

  List<InternshipOffer> get filteredOffers {
    final result = offers.where((offer) {
      final searchable =
          '${offer.company} ${offer.title} ${offer.domain} ${offer.location}'
              .toLowerCase();
      final matchesSearch = searchable.contains(search.toLowerCase().trim());
      final matchesDomain =
          selectedDomains.isEmpty || selectedDomains.contains(offer.domain);
      final matchesType =
          selectedTypes.isEmpty || selectedTypes.contains(offer.type);
      final matchesMode =
          selectedModes.isEmpty || selectedModes.contains(offer.workMode);
      final matchesLocation =
          selectedLocations.isEmpty ||
          selectedLocations.contains(offer.location);
      final matchesDuration = switch (durationRange) {
        'under2' => offer.durationMonths < 2,
        '2to3' => offer.durationMonths >= 2 && offer.durationMonths <= 3,
        '3to4' => offer.durationMonths > 3 && offer.durationMonths <= 4,
        '4to6' => offer.durationMonths > 4 && offer.durationMonths <= 6,
        'over6' => offer.durationMonths > 6,
        _ => true,
      };
      final age = DateTime.now().difference(offer.publishedAt).inDays;
      final matchesPublication = switch (publicationRange) {
        'today' => age >= 0 && age <= 1,
        'week' => age >= 0 && age <= 7,
        'month' => age >= 0 && age <= 30,
        _ => true,
      };
      return matchesSearch &&
          matchesDomain &&
          matchesType &&
          matchesMode &&
          matchesLocation &&
          matchesDuration &&
          matchesPublication;
    }).toList();

    switch (offerSort) {
      case OfferSort.recent:
        result.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      case OfferSort.oldest:
        result.sort((a, b) => a.publishedAt.compareTo(b.publishedAt));
      case OfferSort.shortest:
        result.sort((a, b) => a.durationMonths.compareTo(b.durationMonths));
      case OfferSort.longest:
        result.sort((a, b) => b.durationMonths.compareTo(a.durationMonths));
      case OfferSort.alphabetical:
        result.sort((a, b) => a.title.compareTo(b.title));
    }
    return result;
  }

  List<InternshipOffer> get favoriteOffers {
    final query = favoriteSearch.toLowerCase().trim();
    return offers.where((offer) {
      if (!isFavorite(offer.id)) return false;
      return query.isEmpty ||
          '${offer.company} ${offer.title} ${offer.domain} ${offer.location}'
              .toLowerCase()
              .contains(query);
    }).toList();
  }

  List<InternshipApplication> get visibleApplications {
    final result = applications.where((application) {
      return applicationStatusFilter == null ||
          application.status == applicationStatusFilter;
    }).toList();
    String companyName(InternshipApplication application) =>
        offerById(application.offerId)?.company ?? '';

    switch (applicationSort) {
      case ApplicationSort.newest:
        result.sort((a, b) => b.date.compareTo(a.date));
      case ApplicationSort.oldest:
        result.sort((a, b) => a.date.compareTo(b.date));
      case ApplicationSort.recentlyUpdated:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case ApplicationSort.company:
        result.sort((a, b) => companyName(a).compareTo(companyName(b)));
      case ApplicationSort.status:
        result.sort((a, b) => a.status.index.compareTo(b.status.index));
    }
    return result;
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setFavoriteSearch(String value) {
    favoriteSearch = value;
    notifyListeners();
  }

  void toggleDomain(String value) {
    _toggleSetValue(selectedDomains, value);
  }

  void toggleType(String value) {
    _toggleSetValue(selectedTypes, value);
  }

  void toggleMode(String value) {
    _toggleSetValue(selectedModes, value);
  }

  void toggleLocation(String value) {
    _toggleSetValue(selectedLocations, value);
  }

  void setDurationRange(String? value) {
    durationRange = value;
    notifyListeners();
  }

  void setPublicationRange(String? value) {
    publicationRange = value;
    notifyListeners();
  }

  void setOfferSort(OfferSort value) {
    offerSort = value;
    notifyListeners();
  }

  void clearOfferFilters() {
    selectedDomains.clear();
    selectedTypes.clear();
    selectedModes.clear();
    selectedLocations.clear();
    durationRange = null;
    publicationRange = null;
    offerSort = OfferSort.recent;
    notifyListeners();
  }

  void _toggleSetValue(Set<String> values, String value) {
    if (!values.add(value)) values.remove(value);
    notifyListeners();
  }

  void setApplicationStatusFilter(ApplicationStatus? value) {
    applicationStatusFilter = value;
    notifyListeners();
  }

  void setApplicationSort(ApplicationSort value) {
    applicationSort = value;
    notifyListeners();
  }

  void setRemindersEnabled(bool value) {
    remindersEnabled = value;
    notifyListeners();
  }

  int countApplications(ApplicationStatus? status) {
    if (status == null) return applications.length;
    return applications
        .where((application) => application.status == status)
        .length;
  }

  InternshipOffer? offerById(String offerId) {
    for (final offer in offers) {
      if (offer.id == offerId) return offer;
    }
    return null;
  }

  InternshipApplication? applicationById(String applicationId) {
    for (final application in applications) {
      if (application.id == applicationId) return application;
    }
    return null;
  }

  Company? companyByName(String name) => demoCompanies[name];

  bool hasActiveApplication(String offerId) {
    return applications.any(
      (application) =>
          application.offerId == offerId &&
          application.status != ApplicationStatus.acceptee &&
          application.status != ApplicationStatus.refusee,
    );
  }

  String? createApplication({
    required String offerId,
    required String notes,
    DateTime? submittedAt,
    DateTime? followUpDate,
    DateTime? interviewDate,
  }) {
    if (offerById(offerId) == null) {
      return 'Veuillez sélectionner une offre existante.';
    }
    if (hasActiveApplication(offerId)) {
      return 'Une candidature active existe déjà pour cette offre.';
    }
    final now = DateTime.now();
    final date = submittedAt ?? now;
    if (date.isAfter(now)) {
      return 'La date d’envoi ne peut pas être dans le futur.';
    }
    applications.insert(
      0,
      InternshipApplication(
        id: 'app-${now.microsecondsSinceEpoch}-${_applicationSequence++}',
        offerId: offerId,
        date: date,
        status: ApplicationStatus.envoyee,
        notes: notes.trim(),
        followUpDate: followUpDate,
        interviewDate: interviewDate,
      ),
    );
    notifyListeners();
    return null;
  }

  bool canTransition(ApplicationStatus current, ApplicationStatus next) {
    if (current == ApplicationStatus.acceptee ||
        current == ApplicationStatus.refusee) {
      return false;
    }
    if (current == ApplicationStatus.envoyee) {
      return next == ApplicationStatus.entretien ||
          next == ApplicationStatus.acceptee ||
          next == ApplicationStatus.refusee;
    }
    return current == ApplicationStatus.entretien &&
        (next == ApplicationStatus.acceptee ||
            next == ApplicationStatus.refusee);
  }

  String? updateApplication(
    String applicationId,
    ApplicationStatus status,
    String notes, {
    DateTime? interviewDate,
  }) {
    final index = applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index < 0) return 'Candidature introuvable.';
    final application = applications[index];
    if (!canTransition(application.status, status)) {
      return 'Transition de statut non autorisée.';
    }
    final now = DateTime.now();
    applications[index] = application.copyWith(
      status: status,
      notes: notes.trim(),
      updatedAt: now,
      interviewDate: interviewDate,
      history: [
        ...application.history,
        ApplicationHistoryEvent(status: status, date: now, notes: notes.trim()),
      ],
    );
    notifyListeners();
    return null;
  }

  String? editApplication(
    String applicationId, {
    required String notes,
    DateTime? followUpDate,
    DateTime? interviewDate,
    required bool clearFollowUpDate,
    required bool clearInterviewDate,
  }) {
    final index = applications.indexWhere(
      (application) => application.id == applicationId,
    );
    if (index < 0) return 'Candidature introuvable.';
    applications[index] = applications[index].copyWith(
      notes: notes.trim(),
      updatedAt: DateTime.now(),
      followUpDate: followUpDate,
      interviewDate: interviewDate,
      clearFollowUpDate: clearFollowUpDate,
      clearInterviewDate: clearInterviewDate,
    );
    notifyListeners();
    return null;
  }

  void deleteApplication(String applicationId) {
    applications.removeWhere((application) => application.id == applicationId);
    notifyListeners();
  }
}
