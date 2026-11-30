import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vakit_huzur/data/content_api.dart';
import 'package:vakit_huzur/data/geo_api.dart';
import 'package:vakit_huzur/data/models.dart';
import 'package:vakit_huzur/data/prayer_api.dart';
import 'package:vakit_huzur/notifications/alarm_service.dart';
import 'package:vakit_huzur/state/providers.dart';

Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('AlAdhan parsing', () {
    final istanbul = parseCalendar(fixture('aladhan_istanbul_2026_03.json'));

    test('parses a whole month with Turkish prayer mapping', () {
      expect(istanbul.length, 31);
      final d = istanbul.first;
      expect(d.date, '2026-03-01');
      expect(d.utcOffset, const Duration(hours: 3));
      // İmsak is Fajr (Diyanet convention), all six prayers are in order.
      final t = Prayer.values.map((p) => d.times[p]!).toList();
      for (var i = 1; i < t.length; i++) {
        expect(t[i].isAfter(t[i - 1]), isTrue, reason: '${Prayer.values[i]} after ${Prayer.values[i - 1]}');
      }
      expect(d.hijriYear, 1447);
      expect(d.hijriMonth, inInclusiveRange(9, 10)); // Ramazan 1447 falls in March 2026
    });

    test('DST switch is taken from the API offsets (London, 29 Mar 2026)', () {
      final london = parseCalendar(fixture('aladhan_london_2026_03.json'));
      final before = london.firstWhere((d) => d.date == '2026-03-28');
      final after = london.firstWhere((d) => d.date == '2026-03-30');
      expect(before.utcOffset, Duration.zero);
      expect(after.utcOffset, const Duration(hours: 1));
      // Wall clock stays around noon although the UTC instant shifts by ~1h.
      expect(before.local(Prayer.ogle).hour, 12);
      expect(after.local(Prayer.ogle).hour, 13); // 13:05 BST
    });

    test('JSON round trip keeps instants and offset', () {
      final d = istanbul[10];
      final back = PrayerDay.fromJson(jsonDecode(jsonEncode(d.toJson())));
      expect(back.date, d.date);
      expect(back.utcOffset, d.utcOffset);
      for (final p in Prayer.values) {
        expect(back.times[p], d.times[p]);
      }
    });

    test('parseOffset', () {
      expect(parseOffset('2026-01-01T05:00:00+03:00'), const Duration(hours: 3));
      expect(parseOffset('2026-01-01T05:00:00-04:30'), const Duration(hours: -4, minutes: -30));
      expect(parseOffset('2026-01-01T05:00:00Z'), Duration.zero);
    });
  });

  group('day / next prayer logic', () {
    final days = parseCalendar(fixture('aladhan_istanbul_2026_03.json'));

    test('cityToday uses the city offset, not the phone time zone', () {
      // 22:30 UTC on Mar 10 is already Mar 11 01:30 in Istanbul (+03).
      expect(cityToday(days, DateTime.utc(2026, 3, 10, 22, 30))!.date, '2026-03-11');
      expect(cityToday(days, DateTime.utc(2026, 3, 10, 12))!.date, '2026-03-10');
      expect(cityToday(days, DateTime.utc(2026, 5, 1)), isNull); // not cached -> no stale data
    });

    test('nextPrayer rolls over to tomorrow after yatsı', () {
      final d10 = days.firstWhere((d) => d.date == '2026-03-10');
      final afterIsha = d10.times[Prayer.yatsi]!.add(const Duration(minutes: 1));
      final n = nextPrayer(days, afterIsha)!;
      expect(n.prayer, Prayer.imsak);
      expect(n.day.date, '2026-03-11');
      final beforeDhuhr = d10.times[Prayer.ogle]!.subtract(const Duration(minutes: 1));
      expect(nextPrayer(days, beforeDhuhr)!.prayer, Prayer.ogle);
    });

    test('coversMonth requires today + 29 days', () {
      expect(coversMonth(days, DateTime.utc(2026, 3, 1, 12)), isTrue); // 1..30 present
      expect(coversMonth(days, DateTime.utc(2026, 3, 5, 12)), isFalse); // needs Apr 3
    });
  });

  test('default method per country', () {
    expect(defaultMethodFor('TR'), 13);
    expect(defaultMethodFor('tr'), 13);
    expect(defaultMethodFor('SA'), 4);
    expect(defaultMethodFor('US'), 2);
    expect(defaultMethodFor('DE'), 3);
    expect(defaultMethodFor(''), 3);
  });

  group('content of the day', () {
    test('ayahOfDay is stable, in range and cycles through all 6236 verses', () {
      expect(ayahOfDay('2026-11-29'), ayahOfDay('2026-11-29'));
      final seen = <int>{};
      var d = DateTime.utc(2026);
      for (var i = 0; i < 6236; i++) {
        final n = ayahOfDay(ymd(d));
        expect(n, inInclusiveRange(1, 6236));
        seen.add(n);
        d = d.add(const Duration(days: 1));
      }
      expect(seen.length, 6236);
    });

    test('hadithOfDay alternates collections and differs day to day', () {
      final a = hadithOfDay('2026-11-29'), b = hadithOfDay('2026-11-30');
      expect({a.collection, b.collection}, {'bukhari', 'muslim'});
      expect(a.number, inInclusiveRange(1, 7563));
    });

    test('parseAyah reads Arabic + Diyanet translation', () {
      final a = parseAyah(fixture('alquran_1735.json'));
      expect(a.surah, 13);
      expect(a.ayah, 28);
      expect(a.translator, 'Diyanet İşleri');
      expect(a.translation, contains('Allah'));
      expect(a.arabic, isNotEmpty);
    });
  });

  test('city search keeps same-named cities apart by region/country', () {
    final r = parseSearch(fixture('openmeteo_paris.json'));
    expect(r.length, greaterThan(1));
    expect(r.first.countryCode, 'FR');
    expect(r.map((c) => c.subtitle).toSet().length, r.length);
    expect(parseSearch({}), isEmpty); // no "results" key when nothing found
  });

  group('alarm events', () {
    final days = parseCalendar(fixture('aladhan_istanbul_2026_03.json'));
    final now = DateTime.utc(2026, 3, 1);
    const off = AlarmSetting(enabled: false);

    test('only enabled prayers, future, sorted, with pre-reminders', () {
      final alarms = {for (final p in Prayer.values) p: off}
        ..[Prayer.ogle] = const AlarmSetting(preMinutes: 10, sound: AlarmSound.ezan);
      final ev = buildAlarmEvents(days, alarms, now, limit: 1000);
      expect(ev.length, 31 * 2);
      expect(ev.every((e) => e.prayer == Prayer.ogle), isTrue);
      expect(ev[0].preMinutes, 10);
      expect(ev[1].at.difference(ev[0].at), const Duration(minutes: 10));
      expect(ev[1].sound, AlarmSound.ezan);
      for (var i = 1; i < ev.length; i++) {
        expect(!ev[i].at.isBefore(ev[i - 1].at), isTrue);
      }
    });

    test('past events dropped and iOS-style cap respected', () {
      final all = {for (final p in Prayer.values) p: const AlarmSetting()};
      final mid = days[15].times[Prayer.ikindi]!; // after ikindi of day 16
      final ev = buildAlarmEvents(days, all, mid, limit: 60);
      expect(ev.length, 60);
      expect(ev.first.at.isAfter(mid), isTrue);
      expect(ev.first.prayer, Prayer.aksam);
    });
  });
}
