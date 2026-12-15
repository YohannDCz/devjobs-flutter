import 'dart:io';

import 'package:devjobs/models/job.dart';
import 'package:devjobs/models/job_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final jobs = Job.listFromJson(File('assets/data.json').readAsStringSync());

  test('an empty filter keeps every job', () {
    expect(const JobFilter().isEmpty, isTrue);
    expect(const JobFilter().apply(jobs), hasLength(jobs.length));
  });

  test('query matches the company, case-insensitively', () {
    final result = const JobFilter(query: 'BLOGR').apply(jobs);
    // Regression: the old search only kept the last match.
    expect(result.map((j) => j.id), [2, 15]);
  });

  test('query matches the position', () {
    final result = const JobFilter(query: 'senior software').apply(jobs);
    expect(result, isNotEmpty);
    expect(result.every((j) => j.position.toLowerCase().contains('senior software')), isTrue);
  });

  test('location and full-time filters combine', () {
    final result = const JobFilter(location: 'united kingdom', fullTimeOnly: true).apply(jobs);
    expect(result.map((j) => j.id), [1, 8]);
  });

  test('whitespace around the query is ignored', () {
    expect(const JobFilter(query: '  scoot ').apply(jobs).single.company, 'Scoot');
  });

  test('no match gives an empty list', () {
    expect(const JobFilter(query: 'cobol').apply(jobs), isEmpty);
  });

  test('value equality', () {
    expect(const JobFilter(query: 'a'), const JobFilter(query: 'a'));
    expect(const JobFilter(query: 'a').hashCode, const JobFilter(query: 'a').hashCode);
    expect(const JobFilter(query: 'a'), isNot(const JobFilter(query: 'b')));
  });
}
