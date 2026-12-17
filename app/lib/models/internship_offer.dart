class InternshipOffer {
  const InternshipOffer({
    required this.id,
    required this.company,
    required this.title,
    required this.domain,
    required this.location,
    required this.durationMonths,
    required this.description,
    required this.type,
    required this.workMode,
    required this.publishedAt,
    required this.deadline,
    required this.skills,
    required this.responsibilities,
  });

  final String id;
  final String company;
  final String title;
  final String domain;
  final String location;
  final int durationMonths;
  final String description;
  final String type;
  final String workMode;
  final DateTime publishedAt;
  final DateTime? deadline;
  final List<String> skills;
  final List<String> responsibilities;
}
