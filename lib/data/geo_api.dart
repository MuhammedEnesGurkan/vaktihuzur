import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// City search: Open-Meteo Geocoding (GeoNames data, CC BY 4.0, free, no key).
/// Reverse geocoding for GPS: OpenStreetMap Nominatim (ODbL, max 1 req/s, UA required).
class GeoApi {
  GeoApi([http.Client? client]) : _c = client ?? http.Client();
  final http.Client _c;

  static const _ua = {'User-Agent': 'VakitHuzur/1.0 (open-source prayer times app)'};

  Future<List<City>> search(String query, {String lang = 'tr'}) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search',
        {'name': query, 'count': '20', 'language': lang, 'format': 'json'});
    final res = await _c.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('Geocoding HTTP ${res.statusCode}');
    return parseSearch(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  Future<City> reverse(double lat, double lng, {String lang = 'tr'}) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse',
        {'lat': '$lat', 'lon': '$lng', 'format': 'jsonv2', 'zoom': '10', 'accept-language': lang});
    try {
      final res = await _c.get(uri, headers: _ua).timeout(const Duration(seconds: 15));
      final a = (jsonDecode(utf8.decode(res.bodyBytes))['address'] ?? {}) as Map<String, dynamic>;
      final name = a['town'] ?? a['city'] ?? a['county'] ?? a['village'] ?? a['province'] ?? a['state'];
      return City(
        name: name ?? '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}',
        region: (a['province'] ?? a['state'] ?? '') as String,
        country: (a['country'] ?? '') as String,
        countryCode: ((a['country_code'] ?? '') as String).toUpperCase(),
        lat: lat,
        lng: lng,
      );
    } catch (_) {
      // Prayer times only need coordinates; a name is nice-to-have.
      return City(
          name: '${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}',
          region: '',
          country: '',
          countryCode: '',
          lat: lat,
          lng: lng);
    }
  }
}

List<City> parseSearch(Map<String, dynamic> j) => [
      for (final r in (j['results'] as List? ?? const []).cast<Map<String, dynamic>>())
        City(
          name: r['name'],
          region: [r['admin2'], r['admin1']]
              .whereType<String>()
              .where((s) => s.isNotEmpty && s != r['name'])
              .toSet()
              .join(', '),
          country: (r['country'] as String? ?? '').replaceAll(' Cumhuriyeti', ''),
          countryCode: (r['country_code'] as String? ?? '').toUpperCase(),
          lat: (r['latitude'] as num).toDouble(),
          lng: (r['longitude'] as num).toDouble(),
        ),
    ];

/// Offline shortcuts shown before the user types anything.
const popularCities = <City>[
  City(name: 'İstanbul', region: 'Marmara', country: 'Türkiye', countryCode: 'TR', lat: 41.0082, lng: 28.9784),
  City(name: 'Ankara', region: 'İç Anadolu', country: 'Türkiye', countryCode: 'TR', lat: 39.9334, lng: 32.8597),
  City(name: 'İzmir', region: 'Ege', country: 'Türkiye', countryCode: 'TR', lat: 38.4237, lng: 27.1428),
  City(name: 'Bursa', region: 'Marmara', country: 'Türkiye', countryCode: 'TR', lat: 40.1885, lng: 29.0610),
  City(name: 'Konya', region: 'İç Anadolu', country: 'Türkiye', countryCode: 'TR', lat: 37.8746, lng: 32.4932),
  City(name: 'Mekke', region: 'Mekke', country: 'Suudi Arabistan', countryCode: 'SA', lat: 21.4225, lng: 39.8262),
  City(name: 'Medine', region: 'Medine', country: 'Suudi Arabistan', countryCode: 'SA', lat: 24.4672, lng: 39.6111),
  City(name: 'Berlin', region: 'Berlin', country: 'Almanya', countryCode: 'DE', lat: 52.52, lng: 13.405),
  City(name: 'Londra', region: 'İngiltere', country: 'Birleşik Krallık', countryCode: 'GB', lat: 51.5074, lng: -0.1278),
  City(name: 'New York', region: 'New York', country: 'ABD', countryCode: 'US', lat: 40.7128, lng: -74.006),
];
