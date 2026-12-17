enum ApplicationStatus { envoyee, entretien, acceptee, refusee }

extension ApplicationStatusPresentation on ApplicationStatus {
  String get label => switch (this) {
    ApplicationStatus.envoyee => 'Envoyée',
    ApplicationStatus.entretien => 'Entretien',
    ApplicationStatus.acceptee => 'Acceptée',
    ApplicationStatus.refusee => 'Refusée',
  };

  String get description => switch (this) {
    ApplicationStatus.envoyee =>
      'Votre candidature est enregistrée. Vous êtes en attente d’une réponse.',
    ApplicationStatus.entretien =>
      'Votre candidature progresse. Préparez la prochaine étape.',
    ApplicationStatus.acceptee =>
      'Félicitations, cette opportunité a été acceptée.',
    ApplicationStatus.refusee =>
      'Cette candidature n’a pas abouti. Continuez à explorer.',
  };
}

class ApplicationHistoryEvent {
  const ApplicationHistoryEvent({
    required this.status,
    required this.date,
    this.notes = '',
  });

  final ApplicationStatus status;
  final DateTime date;
  final String notes;
}

class InternshipApplication {
  InternshipApplication({
    required this.id,
    required this.offerId,
    required this.date,
    required this.status,
    required this.notes,
    DateTime? updatedAt,
    this.followUpDate,
    this.interviewDate,
    List<ApplicationHistoryEvent>? history,
  }) : updatedAt = updatedAt ?? date,
       history =
           history ??
           [ApplicationHistoryEvent(status: status, date: date, notes: notes)];

  final String id;
  final String offerId;
  final DateTime date;
  final ApplicationStatus status;
  final String notes;
  final DateTime updatedAt;
  final DateTime? followUpDate;
  final DateTime? interviewDate;
  final List<ApplicationHistoryEvent> history;

  InternshipApplication copyWith({
    ApplicationStatus? status,
    String? notes,
    DateTime? updatedAt,
    DateTime? followUpDate,
    DateTime? interviewDate,
    bool clearFollowUpDate = false,
    bool clearInterviewDate = false,
    List<ApplicationHistoryEvent>? history,
  }) {
    return InternshipApplication(
      id: id,
      offerId: offerId,
      date: date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      followUpDate: clearFollowUpDate
          ? null
          : followUpDate ?? this.followUpDate,
      interviewDate: clearInterviewDate
          ? null
          : interviewDate ?? this.interviewDate,
      history: history ?? this.history,
    );
  }
}
