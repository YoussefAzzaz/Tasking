import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/ui/prayers/adhan_full_screen_alarm.dart';
import 'package:axis/ui/habits/widgets/fajr_alarm_dialog.dart';
import 'package:axis/data/adhan_alarm_service.dart';

void main() {
  group('AdhanFullScreenAlarm Widget Tests', () {
    testWidgets('renders Maghrib prayer name, time, and dismisses cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      late BuildContext savedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              savedContext = context;
              return const Scaffold(body: Center(child: Text('Underlying Screen')));
            },
          ),
        ),
      );

      expect(AdhanAlarmService().isFullScreenAlarmShowing, isFalse);

      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'Maghrib',
        prayerNameAr: 'المغرب',
        prayerTime: '06:15 PM',
        prayerId: 'test_maghrib',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Maghrib'), findsOneWidget);
      expect(find.text('06:15 PM'), findsOneWidget);
      expect(find.text('Dismiss Adhan'), findsOneWidget);
      expect(find.text('Mark as Prayed'), findsOneWidget);
      expect(AdhanAlarmService().isFullScreenAlarmShowing, isTrue);

      await tester.tap(find.text('Dismiss Adhan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Maghrib'), findsNothing);
      expect(find.text('Underlying Screen'), findsOneWidget);
      expect(AdhanAlarmService().isFullScreenAlarmShowing, isFalse);
    });

    testWidgets(
        'Isha renders unified design identically and prevents duplicate stacked screens',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      late BuildContext savedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              savedContext = context;
              return const Scaffold(body: Center(child: Text('Home Root')));
            },
          ),
        ),
      );

      // Simulate duplicate concurrent triggers with inconsistent casing/ID
      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'isha',
        prayerNameAr: 'isha',
        prayerTime: '07:45 PM',
        prayerId: 'prayer_u1_isha',
      );
      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'Isha',
        prayerNameAr: 'العشاء',
        prayerTime: '07:45 PM',
        prayerId: 'isha',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Normalized to canonical 'Isha' with standard Dismiss & Mark as Prayed actions
      expect(find.byType(AdhanFullScreenAlarm), findsOneWidget);
      expect(find.text('Isha'), findsOneWidget);
      expect(find.text('07:45 PM'), findsOneWidget);
      expect(find.text('Dismiss Adhan'), findsOneWidget);
      expect(find.text('Mark as Prayed'), findsOneWidget);

      // Single tap dismiss returns directly to Home Root (no second stacked Isha screen)
      await tester.tap(find.text('Dismiss Adhan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AdhanFullScreenAlarm), findsNothing);
      expect(find.text('Home Root'), findsOneWidget);
    });

    testWidgets('Fajr Mark as Prayed requires solving FajrAlarmDialog challenge',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      late BuildContext savedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              savedContext = context;
              return const Scaffold(body: Center(child: Text('Home Screen')));
            },
          ),
        ),
      );

      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'Fajr',
        prayerNameAr: 'الفجر',
        prayerTime: '05:15 AM',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('Wake Up Challenge to Stop Alarm'), findsOneWidget);
      expect(find.text('Mark as Prayed'), findsOneWidget);

      // Tapping Mark as Prayed opens the full FajrAlarmDialog (no 1-tap bypass)
      await tester.tap(find.text('Mark as Prayed'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(FajrAlarmDialog), findsOneWidget);
      expect(find.text('ROUND 1 OF 3'), findsOneWidget);

      // Clean up active alarm state after test
      AdhanFullScreenAlarm.dismissCurrent(savedContext);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });
  });
}
