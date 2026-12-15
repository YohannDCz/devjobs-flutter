import 'dart:io';

import 'package:devjobs/app.dart';
import 'package:devjobs/data/job_repository.dart';
import 'package:devjobs/screens/job_detail_screen.dart';
import 'package:devjobs/widgets/job_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const desktop = Size(1440, 1800);
const tablet = Size(1000, 1800);
const mobile = Size(375, 1800);

Future<void> pumpApp(WidgetTester tester, {Size size = desktop, ThemeMode mode = ThemeMode.light}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DevjobsApp(
      repository: JobRepository(bundle: _DataBundle()),
      initialThemeMode: mode,
    ),
  );
  // Let the asset load and the SVGs decode.
  await tester.pumpAndSettle();
}

Future<void> search(WidgetTester tester, {String? title, String? location, bool fullTime = false}) async {
  if (title != null) await tester.enterText(find.byKey(const Key('search-title')), title);
  if (location != null) await tester.enterText(find.byKey(const Key('search-location')), location);
  if (fullTime) await tester.tap(find.byKey(const Key('full-time')));
  await tester.tap(find.widgetWithText(FilledButton, 'Search'));
  await tester.pumpAndSettle();
}

int cardCount(WidgetTester tester) => tester.widgetList(find.byType(JobCard, skipOffstage: false)).length;

/// rootBundle decodes large text assets in a background isolate, which never
/// completes under the fake clock of widget tests. This bundle serves
/// `data.json` straight from disk and everything else (SVGs) from rootBundle.
class _DataBundle extends CachingAssetBundle {
  static final _data = File(JobRepository.assetPath).readAsStringSync();

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      key == JobRepository.assetPath ? _data : super.loadString(key, cache: cache);
}

void main() {
  for (final size in [desktop, tablet, mobile]) {
    testWidgets('renders the list without layout errors at ${size.width.toInt()}px', (tester) async {
      await pumpApp(tester, size: size);
      expect(find.byType(JobCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows 12 jobs, then "Load More" shows the rest and disappears', (tester) async {
    await pumpApp(tester, size: const Size(1440, 4000));
    expect(cardCount(tester), 12);

    await tester.tap(find.text('Load More'));
    await tester.pumpAndSettle();
    expect(cardCount(tester), 15);
    expect(find.text('Load More'), findsNothing);
  });

  testWidgets('searching by title keeps every match', (tester) async {
    await pumpApp(tester);
    await search(tester, title: 'blogr');
    expect(cardCount(tester), 2);
  });

  testWidgets('location and full-time filters apply together', (tester) async {
    await pumpApp(tester);
    await search(tester, location: 'United Kingdom', fullTime: true);
    expect(cardCount(tester), 2);
    expect(find.text('Scoot'), findsOneWidget);
    expect(find.text('Maker'), findsOneWidget);
  });

  testWidgets('shows a message when nothing matches', (tester) async {
    await pumpApp(tester);
    await search(tester, title: 'cobol');
    expect(cardCount(tester), 0);
    expect(find.text('No jobs match your search.'), findsOneWidget);
  });

  testWidgets('on mobile the extra filters live in a dialog', (tester) async {
    await pumpApp(tester, size: mobile);
    expect(find.byKey(const Key('search-location')), findsNothing);

    await tester.tap(find.byTooltip('More filters'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search-location')), 'japan');
    await tester.tap(find.byKey(const Key('full-time')));
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    expect(cardCount(tester), 1);
    expect(find.text('Office Lite'), findsOneWidget);
  });

  testWidgets('the switch toggles dark mode', (tester) async {
    await pumpApp(tester);
    BuildContext ctx() => tester.element(find.byType(Scaffold));
    expect(Theme.of(ctx()).brightness, Brightness.light);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(Theme.of(ctx()).brightness, Brightness.dark);
  });

  testWidgets('follows the system theme by default', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, mode: ThemeMode.system);
    expect(Theme.of(tester.element(find.byType(Scaffold))).brightness, Brightness.dark);
  });

  group('detail page', () {
    Future<void> openJob(WidgetTester tester, String position, {Size size = desktop}) async {
      await pumpApp(tester, size: size);
      await tester.tap(find.text(position).first);
      await tester.pumpAndSettle();
      expect(find.byType(JobDetailScreen), findsOneWidget);
    }

    testWidgets('lists every requirement, even when there are fewer than four', (tester) async {
      // Vector (id 3) has 3 requirements: the old page crashed on items[3].
      await openJob(tester, 'Midlevel Back End Engineer');
      expect(tester.takeException(), isNull);
      expect(find.text('Requirements'), findsOneWidget);
      expect(find.text('What You Will Do'), findsOneWidget);
      expect(find.text('•'), findsNWidgets(3));
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('lists every item when there are more than four', (tester) async {
      // Pod (id 5) has 7 requirements and 6 role items.
      await openJob(tester, 'Remote DevOps Engineer');
      expect(find.text('•'), findsNWidgets(7));
      expect(find.text('6'), findsOneWidget);
    });

    for (final size in [tablet, mobile]) {
      testWidgets('lays out without errors at ${size.width.toInt()}px', (tester) async {
        await openJob(tester, 'Senior Software Engineer', size: size);
        expect(tester.takeException(), isNull);
        expect(find.text('Company Site'), findsOneWidget);
        expect(find.text('Apply Now'), findsNWidgets(2));
      });
    }

    testWidgets('the logo goes back to the job list', (tester) async {
      await openJob(tester, 'Senior Software Engineer');
      await tester.tap(find.bySemanticsLabel('devjobs home'));
      await tester.pumpAndSettle();
      expect(find.byType(JobDetailScreen), findsNothing);
      expect(find.byType(JobCard), findsWidgets);
    });
  });
}
