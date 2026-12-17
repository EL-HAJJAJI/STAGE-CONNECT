class Company {
  const Company({
    required this.name,
    required this.industry,
    required this.location,
    required this.tagline,
    required this.description,
    required this.size,
    required this.foundedYear,
    this.website,
  });

  final String name;
  final String industry;
  final String location;
  final String tagline;
  final String description;
  final String size;
  final int foundedYear;
  final String? website;

  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first[0]}${words[1][0]}'.toUpperCase();
  }
}
