import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/data/adhan_alarm_service.dart';
import 'package:axis/data/notifications/notification_ids.dart';
import 'package:axis/data/prayers/adhan_notification_channels.dart';
import 'package:axis/data/prayers/adhan_sound_service.dart';
import 'package:axis/data/prayers/prayer_calculator.dart';
import 'package:axis/data/habits/habit_streak_service.dart';
import 'package:axis/domain/fajr_challenge_engine.dart';
import 'package:axis/ui/prayers/adhan_full_screen_alarm.dart';

void main() {
  group('Adhan Notification Channel & Asset Consistency Tests', () {
    test('all 5 daily prayers resolve matching sound channels for each preset', () {
      const prayerOrders = [1, 2, 3, 4, 5]; // Fajr, Dhuhr, Asr, Maghrib, Isha
      for (final sound in AdhanSoundService.kFamousAdhans) {
        final expectedRawSound = switch (sound.id) {
          'alafasy' => 'resource://raw/res_adhan_alafasy',
          'madinah' => 'resource://raw/res_adhan_madinah',
          _ => 'resource://raw/res_adhan',
        };
        final channels = AdhanNotificationChannels.buildChannels();
        final byKey = {for (final c in channels) c.channelKey: c};

        for (final order in prayerOrders) {
          final isFajr = order == 1;
          final key = AdhanNotificationChannels.channelKeyFor(
            soundId: sound.id,
            isFajr: isFajr,
          );
          expect(byKey.containsKey(key), isTrue,
              reason: 'Missing channel $key for ${sound.id}');
          expect(byKey[key]!.soundSource, expectedRawSound,
              reason: 'Prayer $order used mismatched sound for ${sound.id}');
          expect(
            AdhanNotificationChannels.isAnyAdhanChannel(key),
            isTrue,
            reason: 'Channel $key must be recognized by NotificationController',
          );
        }
      }
    });

    test('bundled Adhan asset files and Android res/raw audio files all exist', () {
      const expectedFiles = [
        'assets/audio/adhan_alafasy.mp3',
        'assets/audio/adhan_makkah.mp3',
        'assets/audio/adhan_madinah.mp3',
        'android/app/src/main/res/raw/res_adhan.mp3',
        'android/app/src/main/res/raw/res_adhan_alafasy.mp3',
        'android/app/src/main/res/raw/res_adhan_madinah.mp3',
      ];
      for (final relPath in expectedFiles) {
        final file = File(relPath);
        expect(file.existsSync(), isTrue, reason: 'Missing audio file: $relPath');
        expect(file.lengthSync(), greaterThan(10000),
            reason: 'Audio file looks empty/corrupt: $relPath');
      }
    });

    test('selectSound invokes onSoundSelectionChanged to refresh all 5 prayer schedules', () async {
      final soundService = AdhanSoundService();
      var refreshedCount = 0;
      soundService.onSoundSelectionChanged = () {
        refreshedCount++;
      };
      addTearDown(() => soundService.onSoundSelectionChanged = null);

      final madinah = AdhanSoundService.kFamousAdhans
          .firstWhere((s) => s.id == 'madinah');
      await soundService.selectSound(madinah);
      expect(refreshedCount, 1);
      expect(soundService.currentSound.id, 'madinah');
    });

    test('canonical prayer names and presentation normalize all 5 prayers uniformly', () {
      expect(AdhanAlarmService.canonicalPrayerName('prayer_u1_isha'), 'Isha');
      expect(AdhanAlarmService.canonicalPrayerNameAr('isha'), 'العشاء');
      expect(AdhanAlarmService.canonicalPrayerName('MAGHRIB'), 'Maghrib');
      expect(AdhanAlarmService.canonicalPrayerNameAr('maghrib'), 'المغرب');
      expect(AdhanAlarmService.canonicalPrayerName('dhuhr'), 'Dhuhr');

      final ishaFromId = AdhanFullScreenAlarm.resolvePrayerPresentation(
        prayerName: 'isha',
        prayerNameAr: 'isha',
        prayerId: 'prayer_u1_isha',
      );
      final ishaCanonical = AdhanFullScreenAlarm.resolvePrayerPresentation(
        prayerName: 'Isha',
        prayerNameAr: 'العشاء',
        prayerId: 'isha',
      );
      expect(ishaFromId.nameEn, ishaCanonical.nameEn);
      expect(ishaFromId.nameAr, ishaCanonical.nameAr);
      expect(ishaFromId.icon, ishaCanonical.icon);
      expect(ishaFromId.accent, ishaCanonical.accent);
    });

    test('Alafasy Adhan MP3 is trimmed to <= 30s and synced between assets and res/raw', () {
      final assetFile = File('assets/audio/adhan_alafasy.mp3');
      final rawFile = File('android/app/src/main/res/raw/res_adhan_alafasy.mp3');
      expect(assetFile.existsSync(), isTrue);
      expect(rawFile.existsSync(), isTrue);

      final assetBytes = assetFile.readAsBytesSync();
      final rawBytes = rawFile.readAsBytesSync();
      expect(assetBytes, equals(rawBytes),
          reason: 'Flutter asset and Android res/raw Alafasy Adhan must stay identical');
      // At 128 kbps (~16 KB/s), <= 30s is <= 500 KB (was ~2.97 MB for full 3m05s Adhan)
      expect(assetBytes.length, greaterThan(150 * 1024));
      expect(assetBytes.length, lessThan(500 * 1024));
    });

    test('daytime prayers never loop audio and Fajr respects fajrAlarmEnabled', () {
      expect(
        AdhanAlarmService.shouldLoopAudio(isFajr: false, fajrAlarmEnabled: true),
        isFalse,
      );
      expect(
        AdhanAlarmService.shouldLoopAudio(isFajr: false, fajrAlarmEnabled: false),
        isFalse,
      );
      expect(
        AdhanAlarmService.shouldLoopAudio(isFajr: true, fajrAlarmEnabled: false),
        isFalse,
      );
      expect(
        AdhanAlarmService.shouldLoopAudio(isFajr: true, fajrAlarmEnabled: true),
        isTrue,
      );
    });

    test('FajrChallengeEngine generates a gentle valid arithmetic problem with positive answer', () {
      final engine = FajrChallengeEngine(random: Random(123));
      expect(FajrChallengeEngine.totalMathRounds, 1);
      for (int i = 0; i < 20; i++) {
        final p = engine.generateProblem();
        expect(p.expectedAnswer, greaterThan(0));
        expect(p.timeLimitSeconds, 0);
        expect(engine.isAnswerCorrect(p, '${p.expectedAnswer}'), isTrue);
        expect(engine.isAnswerCorrect(p, '${p.expectedAnswer + 1}'), isFalse);
      }
    });

    test('formatAdanTime emits ASCII en_US AM/PM parseable for PM prayers', () {
      const calc = PrayerCalculator();
      final maghrib = DateTime(2026, 11, 30, 17, 47);
      final formatted = calc.formatAdanTime(maghrib);
      expect(formatted, '05:47 PM');
      expect(HabitStreakService.parseTimeToMinutes(formatted), 17 * 60 + 47);
    });

    test('Fajr awake follow-up IDs remain disjoint from all daily prayer IDs', () {
      final allIds = {
        for (int i = 1; i <= 5; i++) NotificationIds.adhanForOrder(i),
        for (int i = 1; i <= 5; i++) NotificationIds.adhanNativeAlarmForOrder(i),
        NotificationIds.fajrAwakeFollowup,
        NotificationIds.fajrAwakeNativeAlarm,
        NotificationIds.focusProgress,
        NotificationIds.focusCompleted,
        NotificationIds.keepAliveForeground,
        NotificationIds.keepAliveWakeup,
        NotificationIds.keepAliveRestart,
        NotificationIds.fajrLegacyWakeup,
      };
      expect(allIds.length, 18);
    });
  });
}
