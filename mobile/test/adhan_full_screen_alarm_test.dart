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

      expect(find.byType(AdhanFullScreenAlarm), findsOneWidget);
      expect(find.text('Isha'), findsOneWidget);
      expect(find.text('07:45 PM'), findsOneWidget);
      expect(find.text('Dismiss Adhan'), findsOneWidget);
      expect(find.text('Mark as Prayed'), findsOneWidget);

      await tester.tap(find.text('Dismiss Adhan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AdhanFullScreenAlarm), findsNothing);
      expect(find.text('Home Root'), findsOneWidget);
    });

    testWidgets(
        'daytime Adhan screen disappears automatically when audio playback finishes',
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
              return const Scaffold(body: Center(child: Text('Active App Screen')));
            },
          ),
        ),
      );

      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'Dhuhr',
        prayerNameAr: 'الظهر',
        prayerTime: '12:30 PM',
        prayerId: 'dhuhr',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AdhanFullScreenAlarm), findsOneWidget);

      // Simulate native/player audio completion callback while user is in the app
      AdhanAlarmService().onDismissOverlayRequested?.call();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AdhanFullScreenAlarm), findsNothing);
      expect(find.text('Active App Screen'), findsOneWidget);
      expect(AdhanAlarmService().isFullScreenAlarmShowing, isFalse);

      // Calling dismissCurrent when no alarm is open must not pop user routes
      AdhanFullScreenAlarm.dismissCurrent(savedContext);
      await tester.pump();
      expect(find.text('Active App Screen'), findsOneWidget);
    });

    testWidgets(
        'Fajr offers gentle Quick Check, Snooze 5 min, and direct Mark as Prayed',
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
      expect(find.text("I'm Awake — Quick Check"), findsOneWidget);
      expect(find.text('Snooze 5 min'), findsOneWidget);
      expect(find.text('Mark as Prayed'), findsOneWidget);
      expect(find.byKey(const ValueKey('adhan_mute_sound_button')), findsOneWidget);

      // Opening Quick Check shows gentle 1-question dialog and can be closed back
      await tester.tap(find.text("I'm Awake — Quick Check"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FajrAlarmDialog), findsOneWidget);
      expect(find.text('FAJR WAKE-UP CHECK'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FajrAlarmDialog), findsNothing);

      // Snooze 5 min dismisses Fajr overlay immediately without trapping user
      await tester.tap(find.byKey(const ValueKey('fajr_snooze_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AdhanFullScreenAlarm), findsNothing);
      expect(find.text('Home Screen'), findsOneWidget);
      expect(AdhanAlarmService().isFullScreenAlarmShowing, isFalse);
    });

    testWidgets('Fajr Mark as Prayed dismisses immediately without math gate',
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
              return const Scaffold(body: Center(child: Text('Today Root')));
            },
          ),
        ),
      );

      AdhanFullScreenAlarm.show(
        savedContext,
        prayerName: 'Fajr',
        prayerNameAr: 'الفجر',
        prayerTime: '05:15 AM',
        prayerId: 'fajr',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Mark as Prayed'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(FajrAlarmDialog), findsNothing);
      expect(find.byType(AdhanFullScreenAlarm), findsNothing);
      expect(find.text('Today Root'), findsOneWidget);
    });
  });
}
