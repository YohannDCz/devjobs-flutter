import 'package:flutter/services.dart';

import '../models/job.dart';

/// Loads the job offers bundled in `assets/data.json`.
///
/// The asset is parsed once and cached, so the list and the detail
/// screens share the same data instead of decoding the file each time.
class JobRepository {
  JobRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/data.json';

  final AssetBundle _bundle;
  Future<List<Job>>? _jobs;

  Future<List<Job>> fetchJobs() => _jobs ??= _load();

  Future<Job?> findById(int id) async {
    for (final job in await fetchJobs()) {
      if (job.id == id) return job;
    }
    return null;
  }

  Future<List<Job>> _load() async {
    try {
      return Job.listFromJson(await _bundle.loadString(assetPath));
    } catch (_) {
      _jobs = null; // allow a retry
      rethrow;
    }
  }
}
