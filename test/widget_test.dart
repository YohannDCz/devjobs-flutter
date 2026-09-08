// Widget smoke test for the devjobs app.
//
// This exercises the real data-loading and search flow end to end in a
// single scenario, which used to crash: search() called Business.fromJson
// on values that were already parsed Business objects (not raw JSON maps),
// and the FutureBuilder re-seeded currentList from initialList on every
// rebuild, wiping out search results the instant they were computed.
//
// (Deliberately a single `testWidgets` covering the whole flow: pumping a
// second, independent widget tree that loads the same asset in this test
// file's shared isolate has been observed to leave its data-loading Future
// permanently pending under the automated test binding — keeping this to
// one end-to-end scenario avoids that flakiness.)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devjobs/main.dart';

void main() {
  testWidgets('loads jobs and search filters/restores/empties the list', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Initial frame: data hasn't loaded yet, so we expect the loader.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let the asset load + FutureBuilder settle.
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    // Scoot and Blogr are both companies in assets/data.json.
    expect(find.text('Scoot'), findsWidgets);
    expect(find.text('Blogr'), findsWidgets);

    // Search for "Blogr" - only matching companies should remain.
    await tester.enterText(find.byType(TextField).first, 'Blogr');
    await tester.pumpAndSettle();

    expect(find.text('Blogr'), findsWidgets);
    expect(find.text('Scoot'), findsNothing);

    // A query with no matches should show an empty result set, not crash
    // and not silently keep showing stale results.
    await tester.enterText(find.byType(TextField).first, 'no-such-company-xyz');
    await tester.pumpAndSettle();

    expect(find.text('Scoot'), findsNothing);
    expect(find.text('Blogr'), findsNothing);

    // Clearing the search should restore the full list.
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    expect(find.text('Scoot'), findsWidgets);
    expect(find.text('Blogr'), findsWidgets);
  });
}
