import 'job.dart';

/// Search criteria for the job list.
class JobFilter {
  const JobFilter({this.query = '', this.location = '', this.fullTimeOnly = false});

  /// Matched against the position and the company name.
  final String query;

  /// Matched against the job location.
  final String location;

  final bool fullTimeOnly;

  bool get isEmpty => query.trim().isEmpty && location.trim().isEmpty && !fullTimeOnly;

  bool matches(Job job) {
    final q = query.trim().toLowerCase();
    final loc = location.trim().toLowerCase();
    if (q.isNotEmpty && !job.position.toLowerCase().contains(q) && !job.company.toLowerCase().contains(q)) {
      return false;
    }
    if (loc.isNotEmpty && !job.location.toLowerCase().contains(loc)) return false;
    if (fullTimeOnly && job.contract != Contract.fullTime) return false;
    return true;
  }

  List<Job> apply(Iterable<Job> jobs) => jobs.where(matches).toList(growable: false);

  @override
  bool operator ==(Object other) =>
      other is JobFilter && other.query == query && other.location == location && other.fullTimeOnly == fullTimeOnly;

  @override
  int get hashCode => Object.hash(query, location, fullTimeOnly);
}
