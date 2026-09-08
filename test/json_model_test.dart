// Unit tests for the JSON data model: parsing, round-tripping, and a
// regression guard for the bug where the UI assumed every business had
// exactly 4 requirements/role items and hard-indexed into those lists
// (see lib/views/business/business_description.dart).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devjobs/model/json_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Business.fromJson / toJson', () {
    final Map<String, dynamic> sampleJson = {
      "id": 42,
      "company": "Acme",
      "logo": "assets/logos/acme.svg",
      "logoBackground": "#FFE99210",
      "position": "Software Engineer",
      "postedAt": "1d ago",
      "contract": "Full Time",
      "location": "Remote",
      "website": "acme.com",
      "apply": "acme.com/apply",
      "description": "A great job.",
      "requirements": {
        "content": "Some requirements.",
        "items": ["Item A", "Item B"],
      },
      "role": {
        "content": "Some role description.",
        "items": ["Duty A"],
      },
    };

    test('parses all fields correctly', () {
      final business = Business.fromJson(sampleJson);

      expect(business.id, 42);
      expect(business.company, "Acme");
      expect(business.contract, Contract.FULL_TIME);
      expect(business.location, "Remote");
      expect(business.requirements.items, ["Item A", "Item B"]);
      expect(business.role.items, ["Duty A"]);
    });

    test('maps every contract string used in the data source', () {
      expect(contractValues.map["Full Time"], Contract.FULL_TIME);
      expect(contractValues.map["Part Time"], Contract.PART_TIME);
      expect(contractValues.map["Freelance"], Contract.FREELANCE);
    });

    test('round-trips through toJson/fromJson', () {
      final business = Business.fromJson(sampleJson);
      final roundTripped = Business.fromJson(business.toJson());

      expect(roundTripped.id, business.id);
      expect(roundTripped.company, business.company);
      expect(roundTripped.contract, business.contract);
      expect(roundTripped.requirements.items, business.requirements.items);
      expect(roundTripped.role.items, business.role.items);
    });

    test('requirements/role item counts are not assumed to be 4', () {
      // This is exactly the shape that used to crash the business detail
      // page, which hard-indexed items[0]..items[3].
      final business = Business.fromJson(sampleJson);
      expect(business.requirements.items.length, 2);
      expect(business.role.items.length, 1);
    });
  });

  group('fetchData / dataFromJson against the real asset', () {
    test('loads and parses the bundled assets/data.json without throwing', () async {
      final businesses = await fetchData();

      expect(businesses, isNotEmpty);
      for (final business in businesses) {
        expect(business.id, isPositive);
        expect(business.company, isNotEmpty);
        expect(business.requirements.items, isNotEmpty);
        expect(business.role.items, isNotEmpty);
      }
    });

    test('the real data set includes businesses with fewer than 4 items '
        '(regression guard for the hard-coded items[0..3] bug)', () async {
      final businesses = await fetchData();

      final hasShortRequirements = businesses.any((b) => b.requirements.items.length < 4);
      final hasShortRole = businesses.any((b) => b.role.items.length < 4);

      expect(
        hasShortRequirements || hasShortRole,
        isTrue,
        reason: 'Expected assets/data.json to contain at least one business '
            'with fewer than 4 requirement/role items, to guard against '
            'code that assumes a fixed length of 4.',
      );
    });

    test('dataToJson/dataFromJson round-trips the whole data set', () async {
      final jsonString = await rootBundle.loadString('assets/data.json');
      final businesses = dataFromJson(jsonString);
      final roundTripped = dataFromJson(dataToJson(businesses));

      expect(roundTripped.length, businesses.length);
      for (var i = 0; i < businesses.length; i++) {
        expect(roundTripped[i].id, businesses[i].id);
        expect(roundTripped[i].company, businesses[i].company);
      }
    });
  });
}
