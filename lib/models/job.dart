import 'dart:convert';
import 'dart:ui' show Color;

/// Type of contract offered for a job.
enum Contract {
  fullTime('Full Time'),
  partTime('Part Time'),
  freelance('Freelance');

  const Contract(this.label);

  /// Label used in `data.json` and shown in the UI.
  final String label;

  static Contract fromLabel(String label) => Contract.values.firstWhere(
    (c) => c.label == label,
    orElse: () => throw FormatException('Unknown contract type: $label'),
  );
}

/// A block of text followed by a list of bullet points
/// (used for both the "Requirements" and "What You Will Do" sections).
class JobSection {
  const JobSection({required this.content, required this.items});

  final String content;
  final List<String> items;

  factory JobSection.fromJson(Map<String, dynamic> json) =>
      JobSection(content: json['content'] as String, items: List<String>.unmodifiable(json['items'] as List));

  Map<String, dynamic> toJson() => {'content': content, 'items': items};
}

/// A job offer, as described in `assets/data.json`.
class Job {
  const Job({
    required this.id,
    required this.company,
    required this.logo,
    required this.logoBackground,
    required this.position,
    required this.postedAt,
    required this.contract,
    required this.location,
    required this.website,
    required this.apply,
    required this.description,
    required this.requirements,
    required this.role,
  });

  final int id;
  final String company;
  final String logo;
  final Color logoBackground;
  final String position;
  final String postedAt;
  final Contract contract;
  final String location;
  final String website;
  final String apply;
  final String description;
  final JobSection requirements;
  final JobSection role;

  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'] as int,
    company: json['company'] as String,
    logo: json['logo'] as String,
    logoBackground: parseHexColor(json['logoBackground'] as String),
    position: json['position'] as String,
    postedAt: json['postedAt'] as String,
    contract: Contract.fromLabel(json['contract'] as String),
    location: json['location'] as String,
    website: json['website'] as String,
    apply: json['apply'] as String,
    description: json['description'] as String,
    requirements: JobSection.fromJson(json['requirements'] as Map<String, dynamic>),
    role: JobSection.fromJson(json['role'] as Map<String, dynamic>),
  );

  /// Parses the content of `data.json` into a list of jobs.
  static List<Job> listFromJson(String source) =>
      (jsonDecode(source) as List).map((e) => Job.fromJson(e as Map<String, dynamic>)).toList(growable: false);
}

/// Parses `#RRGGBB` or `#AARRGGBB` (the leading `#` is optional).
Color parseHexColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) {
    throw FormatException('Invalid hex color: $hex');
  }
  return Color(int.parse(value, radix: 16));
}

/// Turns `scoot.com/apply` into a browsable `https://scoot.com/apply` URI.
Uri webUri(String address) =>
    Uri.parse(address.startsWith('http://') || address.startsWith('https://') ? address : 'https://$address');
