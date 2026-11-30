/// Plain data models + JSON (de)serialisation. No codegen on purpose.
library;

enum Prayer { imsak, gunes, ogle, ikindi, aksam, yatsi }

/// AlAdhan timing keys for each prayer. Diyanet's "İmsak" is astronomical Fajr.
const prayerApiKeys = {
  Prayer.imsak: 'Fajr',
  Prayer.gunes: 'Sunrise',
  Prayer.ogle: 'Dhuhr',
  Prayer.ikindi: 'Asr',
  Prayer.aksam: 'Maghrib',
  Prayer.yatsi: 'Isha',
};

class City {
  final String name;
  final String region; // admin1 / admin2, used to tell same-named cities apart
  final String country;
  final String countryCode; // ISO-3166 alpha-2, upper case
  final double lat;
  final double lng;

  const City({
    required this.name,
    required this.region,
    required this.country,
    required this.countryCode,
    required this.lat,
    required this.lng,
  });

  String get subtitle => [region, country].where((s) => s.isNotEmpty).join(', ');

  Map<String, dynamic> toJson() =>
      {'name': name, 'region': region, 'country': country, 'cc': countryCode, 'lat': lat, 'lng': lng};

  factory City.fromJson(Map<String, dynamic> j) => City(
        name: j['name'],
        region: j['region'] ?? '',
        country: j['country'] ?? '',
        countryCode: j['cc'] ?? '',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
      );
}

/// One calendar day of prayer times for the selected city.
class PrayerDay {
  final String date; // yyyy-MM-dd in the city's local calendar
  final Duration utcOffset; // city's UTC offset that day (DST aware, from API)
  final Map<Prayer, DateTime> times; // absolute instants (UTC)
  final int hijriDay, hijriMonth, hijriYear;

  const PrayerDay({
    required this.date,
    required this.utcOffset,
    required this.times,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
  });

  /// Wall-clock time in the city, independent of the phone's own time zone.
  DateTime local(Prayer p) => times[p]!.add(utcOffset);

  Map<String, dynamic> toJson() => {
        'date': date,
        'off': utcOffset.inMinutes,
        't': {for (final e in times.entries) e.key.name: e.value.millisecondsSinceEpoch},
        'h': [hijriDay, hijriMonth, hijriYear],
      };

  factory PrayerDay.fromJson(Map<String, dynamic> j) => PrayerDay(
        date: j['date'],
        utcOffset: Duration(minutes: j['off']),
        times: {
          for (final p in Prayer.values)
            p: DateTime.fromMillisecondsSinceEpoch(j['t'][p.name], isUtc: true),
        },
        hijriDay: j['h'][0],
        hijriMonth: j['h'][1],
        hijriYear: j['h'][2],
      );
}

class Ayah {
  final int number; // global 1..6236
  final String arabic, translation, surahName, surahArabic, translator;
  final int surah, ayah;

  const Ayah({
    required this.number,
    required this.arabic,
    required this.translation,
    required this.surahName,
    required this.surahArabic,
    required this.translator,
    required this.surah,
    required this.ayah,
  });

  Map<String, dynamic> toJson() => {
        'n': number, 'ar': arabic, 'tr': translation, 'sn': surahName,
        'sa': surahArabic, 'by': translator, 's': surah, 'a': ayah,
      };

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        number: j['n'], arabic: j['ar'], translation: j['tr'], surahName: j['sn'],
        surahArabic: j['sa'], translator: j['by'], surah: j['s'], ayah: j['a'],
      );
}

class Hadith {
  final String collection; // bukhari | muslim | nawawi
  final int number;
  final String text;
  final String? arabic;
  final List<String> grades; // "Grader: grade" as given by the source, may be empty

  const Hadith({
    required this.collection,
    required this.number,
    required this.text,
    this.arabic,
    this.grades = const [],
  });

  Map<String, dynamic> toJson() =>
      {'c': collection, 'n': number, 't': text, 'ar': arabic, 'g': grades};

  factory Hadith.fromJson(Map<String, dynamic> j) => Hadith(
        collection: j['c'],
        number: j['n'],
        text: j['t'],
        arabic: j['ar'],
        grades: List<String>.from(j['g'] ?? const []),
      );
}

enum AlarmSound { ezan, chime, system, vibrate, silent }

class AlarmSetting {
  final bool enabled;
  final AlarmSound sound;
  final int preMinutes; // 0 = no early reminder; 5/10/15/30

  const AlarmSetting({this.enabled = true, this.sound = AlarmSound.ezan, this.preMinutes = 0});

  AlarmSetting copyWith({bool? enabled, AlarmSound? sound, int? preMinutes}) => AlarmSetting(
        enabled: enabled ?? this.enabled,
        sound: sound ?? this.sound,
        preMinutes: preMinutes ?? this.preMinutes,
      );

  Map<String, dynamic> toJson() => {'on': enabled, 's': sound.name, 'pre': preMinutes};

  factory AlarmSetting.fromJson(Map<String, dynamic> j) => AlarmSetting(
        enabled: j['on'] ?? true,
        sound: AlarmSound.values.asNameMap()[j['s']] ?? AlarmSound.ezan,
        preMinutes: j['pre'] ?? 0,
      );
}

class AppSettings {
  final int? method; // AlAdhan method id; null = pick by country
  final int school; // 0 standard (Şafii/Diyanet), 1 Hanefi asr
  final int highLatRule; // AlAdhan latitudeAdjustmentMethod: 1 mid-night, 2 1/7, 3 angle
  final String theme; // system | light | dark
  final String locale; // tr | en

  const AppSettings({
    this.method,
    this.school = 0,
    this.highLatRule = 3,
    this.theme = 'system',
    this.locale = 'tr',
  });

  AppSettings copyWith({int? Function()? method, int? school, int? highLatRule, String? theme, String? locale}) =>
      AppSettings(
        method: method != null ? method() : this.method,
        school: school ?? this.school,
        highLatRule: highLatRule ?? this.highLatRule,
        theme: theme ?? this.theme,
        locale: locale ?? this.locale,
      );

  Map<String, dynamic> toJson() =>
      {'m': method, 'school': school, 'hl': highLatRule, 'theme': theme, 'loc': locale};

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        method: j['m'],
        school: j['school'] ?? 0,
        highLatRule: j['hl'] ?? 3,
        theme: j['theme'] ?? 'system',
        locale: j['loc'] ?? 'tr',
      );
}

/// A favourited verse or hadith (stored as its own JSON).
class Favorite {
  final String id; // "ayah:1735" / "hadith:bukhari:13"
  final Ayah? ayah;
  final Hadith? hadith;

  const Favorite({required this.id, this.ayah, this.hadith});

  factory Favorite.ofAyah(Ayah a) => Favorite(id: 'ayah:${a.number}', ayah: a);
  factory Favorite.ofHadith(Hadith h) => Favorite(id: 'hadith:${h.collection}:${h.number}', hadith: h);

  Map<String, dynamic> toJson() => {'id': id, 'a': ayah?.toJson(), 'h': hadith?.toJson()};

  factory Favorite.fromJson(Map<String, dynamic> j) => Favorite(
        id: j['id'],
        ayah: j['a'] == null ? null : Ayah.fromJson(j['a']),
        hadith: j['h'] == null ? null : Hadith.fromJson(j['h']),
      );
}
