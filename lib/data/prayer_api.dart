import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// AlAdhan prayer-times API (https://aladhan.com/prayer-times-api). Free, no key.
class PrayerApi {
  PrayerApi([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  /// Fetches one Gregorian month. Timings come back as ISO-8601 with the city's
  /// own UTC offset (iso8601=true), so DST is handled by the API.
  Future<List<PrayerDay>> month({
    required double lat,
    required double lng,
    required int year,
    required int month,
    required int method,
    required int school,
    required int highLatRule,
  }) async {
    final uri = Uri.https('api.aladhan.com', '/v1/calendar/$year/$month', {
      'latitude': '$lat',
      'longitude': '$lng',
      'method': '$method',
      'school': '$school',
      'latitudeAdjustmentMethod': '$highLatRule',
      'iso8601': 'true',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('AlAdhan HTTP ${res.statusCode}');
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return parseCalendar(body);
  }
}

/// Pure parser, unit tested against a recorded response.
List<PrayerDay> parseCalendar(Map<String, dynamic> body) {
  final data = body['data'] as List;
  return [
    for (final d in data.cast<Map<String, dynamic>>())
      () {
        final timings = d['timings'] as Map<String, dynamic>;
        final greg = (d['date']['gregorian']['date'] as String).split('-'); // DD-MM-YYYY
        final hijri = d['date']['hijri'] as Map<String, dynamic>;
        final dhuhr = timings['Dhuhr'] as String;
        return PrayerDay(
          date: '${greg[2]}-${greg[1]}-${greg[0]}',
          utcOffset: parseOffset(dhuhr),
          times: {
            for (final e in prayerApiKeys.entries) e.key: DateTime.parse(timings[e.value] as String).toUtc(),
          },
          hijriDay: int.parse(hijri['day']),
          hijriMonth: hijri['month']['number'] as int,
          hijriYear: int.parse(hijri['year']),
        );
      }(),
  ];
}

/// "2026-11-01T12:37:00+03:00" -> 3h. Also handles "Z" and negative offsets.
Duration parseOffset(String iso) {
  if (iso.endsWith('Z')) return Duration.zero;
  final m = RegExp(r'([+-])(\d{2}):?(\d{2})$').firstMatch(iso);
  if (m == null) return Duration.zero;
  final d = Duration(hours: int.parse(m[2]!), minutes: int.parse(m[3]!));
  return m[1] == '-' ? -d : d;
}

/// Default calculation method per country (AlAdhan ids). User can override.
int defaultMethodFor(String countryCode) => const {
      'TR': 13, // Diyanet İşleri Başkanlığı
      'SA': 4, 'YE': 4, // Umm al-Qura
      'US': 2, 'CA': 2, // ISNA
      'EG': 5, 'SD': 5, 'LY': 5, 'SY': 5, 'LB': 5, 'IQ': 5,
      'PK': 1, 'IN': 1, 'BD': 1, 'AF': 1,
      'IR': 7,
      'AE': 16, 'OM': 8, 'BH': 8,
      'KW': 9, 'QA': 10, 'SG': 11, 'FR': 12, 'RU': 14,
      'MY': 17, 'TN': 18, 'DZ': 19, 'ID': 20, 'MA': 21, 'PT': 22, 'JO': 23, 'PS': 23,
    }[countryCode.toUpperCase()] ??
    3; // Muslim World League

/// Method list for the settings picker (id -> display name).
const calculationMethods = <int, String>{
  13: 'Diyanet İşleri Başkanlığı (Türkiye)',
  3: 'Muslim World League',
  2: 'ISNA (Kuzey Amerika)',
  4: 'Ümmü’l-Kurâ (Mekke)',
  5: 'Mısır Genel Araştırma Kurumu',
  1: 'Karaçi İslami İlimler Üniversitesi',
  7: 'Tahran Jeofizik Enstitüsü',
  8: 'Körfez Bölgesi',
  9: 'Kuveyt',
  10: 'Katar',
  11: 'Singapur (MUIS)',
  12: 'Fransa (UOIF)',
  14: 'Rusya Müslümanları Dini İdaresi',
  15: 'Moonsighting Committee',
  16: 'Dubai',
  17: 'Malezya (JAKIM)',
  18: 'Tunus',
  19: 'Cezayir',
  20: 'Endonezya (KEMENAG)',
  21: 'Fas',
  22: 'Portekiz',
  23: 'Ürdün',
};
