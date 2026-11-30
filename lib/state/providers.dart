import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/store.dart';
import '../data/content_api.dart';
import '../data/geo_api.dart';
import '../data/models.dart';
import '../data/prayer_api.dart';

/// Overridden in main() with the opened Hive store.
final storeProvider = Provider<Store>((ref) => throw UnimplementedError('storeProvider not overridden'));

final prayerApiProvider = Provider((ref) => PrayerApi());
final quranApiProvider = Provider((ref) => QuranApi());
final hadithApiProvider = Provider((ref) => HadithApi());
final geoApiProvider = Provider((ref) => GeoApi());

// ---------------------------------------------------------------- city / settings

class CityNotifier extends Notifier<City?> {
  @override
  City? build() {
    final j = ref.read(storeProvider).read('city');
    return j == null ? null : City.fromJson(j);
  }

  Future<void> set(City c) async {
    await ref.read(storeProvider).write('city', c.toJson());
    state = c;
  }
}

final cityProvider = NotifierProvider<CityNotifier, City?>(CityNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final j = ref.read(storeProvider).read('settings');
    return j == null ? const AppSettings() : AppSettings.fromJson(j);
  }

  Future<void> update(AppSettings s) async {
    await ref.read(storeProvider).write('settings', s.toJson());
    state = s;
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

/// Effective AlAdhan method for the current city (user override > country default).
final methodProvider = Provider<int>((ref) {
  final s = ref.watch(settingsProvider);
  return s.method ?? defaultMethodFor(ref.watch(cityProvider)?.countryCode ?? '');
});

// ---------------------------------------------------------------- alarms

const defaultAlarms = {
  Prayer.imsak: AlarmSetting(),
  Prayer.gunes: AlarmSetting(enabled: false, sound: AlarmSound.chime),
  Prayer.ogle: AlarmSetting(),
  Prayer.ikindi: AlarmSetting(),
  Prayer.aksam: AlarmSetting(),
  Prayer.yatsi: AlarmSetting(),
};

class AlarmsNotifier extends Notifier<Map<Prayer, AlarmSetting>> {
  @override
  Map<Prayer, AlarmSetting> build() {
    final j = ref.read(storeProvider).read('alarms') as Map<String, dynamic>?;
    return {
      for (final p in Prayer.values)
        p: j?[p.name] == null ? defaultAlarms[p]! : AlarmSetting.fromJson(j![p.name]),
    };
  }

  Future<void> set(Prayer p, AlarmSetting a) async {
    state = {...state, p: a};
    await ref.read(storeProvider).write('alarms', {for (final e in state.entries) e.key.name: e.value.toJson()});
  }
}

final alarmsProvider = NotifierProvider<AlarmsNotifier, Map<Prayer, AlarmSetting>>(AlarmsNotifier.new);

// ---------------------------------------------------------------- prayer times

class PrayerState {
  final List<PrayerDay> days;
  final DateTime? fetchedAt;
  final bool offline; // last refresh failed; showing cached data
  const PrayerState(this.days, this.fetchedAt, {this.offline = false});
}

String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// The PrayerDay that is "today" in the city's own time zone (null if not cached).
PrayerDay? cityToday(List<PrayerDay> days, DateTime nowUtc) {
  for (final d in days) {
    if (ymd(nowUtc.add(d.utcOffset)) == d.date) return d;
  }
  return null;
}

/// Next prayer strictly after [nowUtc] across cached days.
({Prayer prayer, DateTime at, PrayerDay day})? nextPrayer(List<PrayerDay> days, DateTime nowUtc) {
  for (final d in days) {
    for (final p in Prayer.values) {
      if (d.times[p]!.isAfter(nowUtc)) return (prayer: p, at: d.times[p]!, day: d);
    }
  }
  return null;
}

/// True when cache holds today and at least the next 29 days.
bool coversMonth(List<PrayerDay> days, DateTime nowUtc) {
  final today = cityToday(days, nowUtc);
  if (today == null) return false;
  final need = ymd(DateTime.parse(today.date).add(const Duration(days: 29)));
  return days.any((d) => d.date == need);
}

class PrayerNotifier extends AsyncNotifier<PrayerState> {
  String _key(City c) {
    final s = ref.read(settingsProvider);
    return '${c.lat.toStringAsFixed(4)},${c.lng.toStringAsFixed(4)},${ref.read(methodProvider)},${s.school},${s.highLatRule}';
  }

  @override
  Future<PrayerState> build() async {
    final city = ref.watch(cityProvider);
    ref.watch(methodProvider);
    ref.watch(settingsProvider.select((s) => (s.school, s.highLatRule)));
    if (city == null) return const PrayerState([], null);

    final cached = _readCache(city);
    if (cached != null && coversMonth(cached.days, DateTime.now().toUtc())) return cached;
    return _fetch(city, cached);
  }

  PrayerState? _readCache(City city) {
    final j = ref.read(storeProvider).read('prayer_cache');
    if (j == null || j['key'] != _key(city)) return null;
    return PrayerState(
      [for (final d in j['days']) PrayerDay.fromJson(d)],
      DateTime.tryParse(j['at'] ?? ''),
    );
  }

  Future<PrayerState> _fetch(City city, PrayerState? cached) async {
    final s = ref.read(settingsProvider);
    final method = ref.read(methodProvider);
    try {
      final now = DateTime.now();
      final days = <PrayerDay>[];
      // ponytail: whole months from AlAdhan; 2 calls normally, a 3rd only near month end.
      for (var i = 0; i < 3; i++) {
        final m = DateTime(now.year, now.month + i);
        days.addAll(await ref.read(prayerApiProvider).month(
            lat: city.lat, lng: city.lng, year: m.year, month: m.month,
            method: method, school: s.school, highLatRule: s.highLatRule));
        if (coversMonth(days, now.toUtc())) break;
      }
      final fresh = PrayerState(days, DateTime.now());
      await ref.read(storeProvider).write('prayer_cache', {
        'key': _key(city),
        'at': fresh.fetchedAt!.toIso8601String(),
        'days': [for (final d in days) d.toJson()],
      });
      return fresh;
    } catch (e) {
      if (cached != null && cached.days.isNotEmpty) {
        return PrayerState(cached.days, cached.fetchedAt, offline: true);
      }
      rethrow;
    }
  }

  Future<void> refresh() async {
    final city = ref.read(cityProvider);
    if (city == null) return;
    final cached = state.value ?? _readCache(city);
    state = await AsyncValue.guard(() => _fetch(city, cached));
  }
}

final prayerProvider = AsyncNotifierProvider<PrayerNotifier, PrayerState>(PrayerNotifier.new);

/// One tick per second for countdowns. Only the countdown widgets watch it.
final clockProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
);

// ---------------------------------------------------------------- daily content

class Daily<T> {
  final T item;
  final bool fromPreviousDay; // offline fallback: shown with a notice, never as "today's"
  const Daily(this.item, {this.fromPreviousDay = false});
}

/// Fetch-once-per-day with fallback to the last stored item.
Future<Daily<T>> _daily<T>(
  Ref ref,
  String kind,
  Future<T> Function(String today) fetch,
  Map<String, dynamic> Function(T) toJson,
  T Function(Map<String, dynamic>) fromJson,
) async {
  final store = ref.read(storeProvider);
  final today = ymd(DateTime.now());
  final last = store.read('${kind}_last') as Map<String, dynamic>?;
  if (last != null && last['date'] == today) return Daily(fromJson(last['item']));
  try {
    final item = await fetch(today);
    await store.write('${kind}_last', {'date': today, 'item': toJson(item)});
    return Daily(item);
  } catch (_) {
    if (last != null) return Daily(fromJson(last['item']), fromPreviousDay: true);
    rethrow;
  }
}

final verseProvider = FutureProvider<Daily<Ayah>>((ref) => _daily(
      ref,
      'verse',
      (today) => ref.read(quranApiProvider).ayah(ayahOfDay(today)),
      (a) => a.toJson(),
      Ayah.fromJson,
    ));

final hadithProvider = FutureProvider<Daily<Hadith>>((ref) => _daily(
      ref,
      'hadith',
      (today) async {
        final pick = hadithOfDay(today);
        // Some numbers are missing or untranslated in the dataset: probe forward a little.
        for (var n = pick.number; n < pick.number + 10; n++) {
          final h = await ref.read(hadithApiProvider).fetch(pick.collection, n);
          if (h != null) return h;
        }
        throw Exception('no hadith found near ${pick.number}');
      },
      (h) => h.toJson(),
      Hadith.fromJson,
    ));

// ---------------------------------------------------------------- favourites

class FavoritesNotifier extends Notifier<List<Favorite>> {
  @override
  List<Favorite> build() => [
        for (final j in (ref.read(storeProvider).read('favorites') as List? ?? const [])) Favorite.fromJson(j),
      ];

  bool contains(String id) => state.any((f) => f.id == id);

  Future<void> toggle(Favorite f) async {
    state = contains(f.id) ? state.where((x) => x.id != f.id).toList() : [f, ...state];
    await ref.read(storeProvider).write('favorites', [for (final x in state) x.toJson()]);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<Favorite>>(FavoritesNotifier.new);

/// Debounced search results for the city screen.
final citySearchProvider = FutureProvider.autoDispose.family<List<City>, String>((ref, q) async {
  if (q.trim().length < 2) return const [];
  await Future<void>.delayed(const Duration(milliseconds: 450));
  var cancelled = false;
  ref.onDispose(() => cancelled = true);
  if (cancelled) return const [];
  return ref.read(geoApiProvider).search(q.trim(), lang: ref.read(settingsProvider).locale);
});
