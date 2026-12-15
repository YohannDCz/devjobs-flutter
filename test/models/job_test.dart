import 'dart:io';
import 'dart:ui';

import 'package:devjobs/models/job.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Job.listFromJson', () {
    late List<Job> jobs;

    setUpAll(() => jobs = Job.listFromJson(File('assets/data.json').readAsStringSync()));

    test('parses every job of the bundled data', () {
      expect(jobs, hasLength(15));
      expect(jobs.map((j) => j.id).toSet(), hasLength(15), reason: 'ids must be unique');
    });

    test('maps fields of the first job', () {
      final scoot = jobs.first;
      expect(scoot.company, 'Scoot');
      expect(scoot.contract, Contract.fullTime);
      expect(scoot.logoBackground, const Color(0xFFE99210));
      expect(scoot.requirements.items, isNotEmpty);
      expect(scoot.role.items, isNotEmpty);
    });

    test('every logo points to an existing asset', () {
      for (final job in jobs) {
        expect(File(job.logo).existsSync(), isTrue, reason: job.logo);
      }
    });
  });

  group('Contract', () {
    test('round-trips its label', () {
      for (final c in Contract.values) {
        expect(Contract.fromLabel(c.label), c);
      }
    });

    test('rejects an unknown label', () {
      expect(() => Contract.fromLabel('Internship'), throwsFormatException);
    });
  });

  group('parseHexColor', () {
    test('accepts 6 and 8 digit values, with or without #', () {
      expect(parseHexColor('#5964E0'), const Color(0xFF5964E0));
      expect(parseHexColor('805964E0'), const Color(0x805964E0));
    });

    test('rejects malformed values', () {
      expect(() => parseHexColor('#123'), throwsFormatException);
    });
  });

  group('webUri', () {
    test('adds https when the scheme is missing', () {
      expect(webUri('scoot.com/apply').toString(), 'https://scoot.com/apply');
    });

    test('keeps an existing scheme', () {
      expect(webUri('http://example.com').toString(), 'http://example.com');
    });
  });

  test('JobSection.toJson mirrors fromJson', () {
    final json = {
      'content': 'c',
      'items': ['a', 'b'],
    };
    expect(JobSection.fromJson(json).toJson(), json);
  });
}
