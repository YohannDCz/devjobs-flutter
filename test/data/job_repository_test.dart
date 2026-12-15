import 'dart:io';

import 'package:devjobs/data/job_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.responses);

  /// Answers, in order, for each load of the data file. A `null` answer fails.
  final List<String?> responses;
  int loads = 0;

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final response = responses[loads++];
    if (response == null) throw FlutterError('Unable to load asset: $key');
    return response;
  }
}

void main() {
  final json = File('assets/data.json').readAsStringSync();

  test('loads the data file once and caches it', () async {
    final bundle = _FakeBundle([json]);
    final repo = JobRepository(bundle: bundle);

    expect(await repo.fetchJobs(), hasLength(15));
    expect(await repo.fetchJobs(), hasLength(15));
    expect((await repo.findById(3))?.company, 'Vector');
    expect(bundle.loads, 1);
  });

  test('findById returns null for an unknown id', () async {
    expect(await JobRepository(bundle: _FakeBundle([json])).findById(999), isNull);
  });

  test('a failed load can be retried', () async {
    final repo = JobRepository(bundle: _FakeBundle([null, json]));

    await expectLater(repo.fetchJobs(), throwsA(isA<FlutterError>()));
    expect(await repo.fetchJobs(), hasLength(15));
  });
}
