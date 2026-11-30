import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

Future<Map<String, dynamic>> _getJson(http.Client c, Uri uri) async {
  final res = await c.get(uri).timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode} ${uri.host}');
  return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
}

/// AlQuran Cloud (https://alquran.cloud/api). Arabic: quran-uthmani, Turkish: tr.diyanet.
class QuranApi {
  QuranApi([http.Client? client]) : _c = client ?? http.Client();
  final http.Client _c;

  static const translation = 'tr.diyanet';

  Future<Ayah> ayah(int number) async {
    final j = await _getJson(_c, Uri.https('api.alquran.cloud', '/v1/ayah/$number/editions/quran-uthmani,$translation'));
    return parseAyah(j);
  }
}

Ayah parseAyah(Map<String, dynamic> j) {
  final list = (j['data'] as List).cast<Map<String, dynamic>>();
  final ar = list.firstWhere((e) => e['edition']['language'] == 'ar');
  final tr = list.firstWhere((e) => e['edition']['language'] != 'ar');
  return Ayah(
    number: ar['number'],
    arabic: ar['text'],
    translation: tr['text'],
    surahName: ar['surah']['englishName'],
    surahArabic: ar['surah']['name'],
    translator: tr['edition']['name'],
    surah: ar['surah']['number'],
    ayah: ar['numberInSurah'],
  );
}

/// hadith-api by fawazahmed0 served from jsDelivr (Unlicense / public domain dataset).
/// UmmahAPI was evaluated but has no Turkish text, so this is the Turkish source.
class HadithApi {
  HadithApi([http.Client? client]) : _c = client ?? http.Client();
  final http.Client _c;

  static const _base = '/gh/fawazahmed0/hadith-api@1/editions';

  /// Returns null when the number does not exist or the Turkish text is empty/too long.
  Future<Hadith?> fetch(String collection, int number) async {
    final Map<String, dynamic> tr;
    try {
      tr = await _getJson(_c, Uri.https('cdn.jsdelivr.net', '$_base/tur-$collection/$number.min.json'));
    } on Exception catch (e) {
      if (e.toString().contains('HTTP 404')) return null;
      rethrow;
    }
    final h = (tr['hadiths'] as List).first as Map<String, dynamic>;
    final text = (h['text'] as String).trim();
    if (text.isEmpty || text.length > 700) return null; // ponytail: keep cards readable
    String? arabic;
    try {
      final ar = await _getJson(_c, Uri.https('cdn.jsdelivr.net', '$_base/ara-$collection/$number.min.json'));
      arabic = ((ar['hadiths'] as List).first['text'] as String).trim();
    } catch (_) {} // Arabic is optional
    return Hadith(
      collection: collection,
      number: number,
      text: text,
      arabic: (arabic?.isEmpty ?? true) ? null : arabic,
      grades: [
        for (final g in (h['grades'] as List? ?? const []).cast<Map<String, dynamic>>()) '${g['name']}: ${g['grade']}',
      ],
    );
  }
}

/// Days since 2020-01-01 for a yyyy-MM-dd string; the seed for "of the day" content.
int dayIndex(String ymd) =>
    DateTime.utc(int.parse(ymd.substring(0, 4)), int.parse(ymd.substring(5, 7)), int.parse(ymd.substring(8, 10)))
        .difference(DateTime.utc(2020))
        .inDays;

/// 7919 is prime and coprime with 6236, so this walks every verse before repeating.
int ayahOfDay(String ymd) => (dayIndex(ymd) * 7919) % 6236 + 1;

/// Alternates the two Sahih collections; caller probes forward on gaps.
({String collection, int number}) hadithOfDay(String ymd) {
  final i = dayIndex(ymd);
  const sizes = {'bukhari': 7563, 'muslim': 7563};
  final c = i.isEven ? 'bukhari' : 'muslim';
  return (collection: c, number: (i * 7919) % sizes[c]! + 1);
}
