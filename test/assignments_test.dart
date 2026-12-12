import 'package:campuslife/app.dart';
import 'package:campuslife/core/settings/settings_controller.dart';
import 'package:campuslife/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('extension keeps the original deadline and the history', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(assignmentsProvider.notifier);
    final before = container.read(assignmentsProvider).last;

    controller.extend(before.id, DateTime(2030), 'reason');
    controller.toggleCompleted(before.id);

    final after = container.read(assignmentsProvider).last;
    expect(after.originalDeadline, before.originalDeadline);
    expect(after.deadline, DateTime(2030));
    expect(after.extensions, hasLength(1));
    expect(after.isCompleted, isTrue);
  });

  testWidgets('assignment forms open and save', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const CampusLifeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('دروس').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ساختمان داده‌ها').last);
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.text('تمدید مهلت'));
    await tester.tap(find.textContaining('مهلت جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('ذخیره'), findsNothing);

    await tapVisible(find.text('تکلیف جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'تمرین تازه');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('ذخیره'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('آزمون‌ها'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('آزمون‌ها'));
    await tester.pumpAndSettle();
    await tapVisible(find.text('آزمون جدید'));
    await tester.enterText(find.byType(TextFormField).at(1), 'تالار ۱');
    await tapVisible(find.text('ذخیره'));
    expect(find.text('ذخیره'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
