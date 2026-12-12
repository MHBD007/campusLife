import 'package:campuslife/app.dart';
import 'package:campuslife/core/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('class, course, profile and event forms save', (tester) async {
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

    Future<void> tap(Finder finder) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> saved() async {
      await tap(find.text('ذخیره'));
      expect(find.text('ذخیره'), findsNothing);
      expect(tester.takeException(), isNull);
    }

    await tap(find.text('برنامه').last);
    await tap(find.text('کلاس جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'کلاس ۱');
    await saved();

    await tap(find.text('دروس').last);
    await tap(find.text('درس جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'درس آزمایشی');
    await saved();
    expect(find.text('درس آزمایشی'), findsOneWidget);

    await tap(find.text('درس آزمایشی'));
    await tap(find.text('پروژه‌ها'));
    await tap(find.text('پروژه جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'پروژه');
    await saved();
    await tap(find.text('فاز جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'فاز');
    await saved();
    await tap(find.text('وظیفه جدید'));
    await tester.enterText(find.byType(TextFormField).first, 'کار');
    await saved();

    await tap(find.text('پروفایل').last);
    await tap(find.byTooltip('ویرایش پروفایل'));
    await saved();

    await tap(find.text('تقویم').last);
    await tap(find.byTooltip('رویدادها'));
    await tap(find.text('رویداد جدید'));
    await tester.enterText(find.byType(TextFormField).at(0), 'رویداد');
    await tester.enterText(find.byType(TextFormField).at(1), 'سالن');
    await saved();
  });
}
