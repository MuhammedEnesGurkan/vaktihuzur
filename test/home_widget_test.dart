import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vakit_huzur/core/store.dart';
import 'package:vakit_huzur/core/theme.dart';
import 'package:vakit_huzur/data/geo_api.dart';
import 'package:vakit_huzur/data/models.dart';
import 'package:vakit_huzur/data/prayer_api.dart';
import 'package:vakit_huzur/features/home_screen.dart';
import 'package:vakit_huzur/features/times_screen.dart';
import 'package:vakit_huzur/l10n/app_localizations.dart';
import 'package:vakit_huzur/state/providers.dart';

late Store store;
final days = parseCalendar(
    jsonDecode(File('test/fixtures/aladhan_istanbul_2026_03.json').readAsStringSync()) as Map<String, dynamic>);
// 10 Mar 2026, 15:00 Istanbul -> next prayer is İkindi or Akşam depending on the day.
final fixedNow = DateTime.utc(2026, 3, 10, 12);

class FakePrayer extends PrayerNotifier {
  FakePrayer({this.offline = false});
  final bool offline;
  @override
  Future<PrayerState> build() async => PrayerState(days, DateTime.utc(2026, 3, 9), offline: offline);
}

class FailingPrayer extends PrayerNotifier {
  @override
  Future<PrayerState> build() async => throw Exception('offline');
}

Widget app(Widget child, {PrayerNotifier Function()? prayer, Brightness b = Brightness.light}) => ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        prayerProvider.overrideWith(prayer ?? FakePrayer.new),
        clockProvider.overrideWith((ref) => Stream.value(fixedNow.toLocal())),
        verseProvider.overrideWith((ref) async => const Daily(Ayah(
              number: 1735, arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ', translation: 'Kalpler ancak Allah\'ı anmakla huzur bulur.',
              surahName: "Ar-Ra'd", surahArabic: 'الرعد', translator: 'Diyanet İşleri', surah: 13, ayah: 28))),
        hadithProvider.overrideWith((ref) async => const Daily(
              Hadith(collection: 'bukhari', number: 13, text: 'Test hadis metni.'),
              fromPreviousDay: true,
            )),
      ],
      child: MaterialApp(
        theme: buildTheme(b),
        locale: const Locale('tr'),
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    Hive.init(Directory.systemTemp.createTempSync('vakit_test').path);
    store = await Store.open('test');
    await store.write('city', popularCities.first.toJson()); // İstanbul
  });

  testWidgets('home shows city, six prayers, countdown, verse and hadith', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('İstanbul'), findsOneWidget);
    for (final name in ['İmsak', 'Güneş', 'Öğle', 'İkindi', 'Akşam', 'Yatsı']) {
      expect(find.text(name), findsWidgets);
    }
    expect(find.text('Sıradaki Namaz'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d{2}:\d{2}:\d{2}$')), findsOneWidget);
    expect(find.text('Günün Ayeti'), findsOneWidget);
    expect(find.textContaining('Ra\'d Sûresi, 28. Âyet'), findsOneWidget);
    // hadith came from a previous day -> explicit offline notice
    await tester.scrollUntilVisible(find.text('Günün Hadisi'), 200);
    expect(find.textContaining('son kaydedilen'), findsOneWidget);
    // hijri date line
    expect(find.textContaining('1447'), findsWidgets);
  });

  testWidgets('offline banner when serving cached times', (tester) async {
    await tester.pumpWidget(app(const HomeScreen(), prayer: () => FakePrayer(offline: true)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Çevrimdışı'), findsWidgets);
  });

  testWidgets('error state with retry when nothing is cached', (tester) async {
    await tester.pumpWidget(app(const HomeScreen(), prayer: FailingPrayer.new));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar dene'), findsWidgets);
  });

  testWidgets('times screen: monthly table and alarm toggle persists', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(const TimesScreen(), b: Brightness.dark));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(6));

    await tester.tap(find.byType(Switch).first); // İmsak alarm off
    await tester.pumpAndSettle();
    final saved = store.read('alarms') as Map<String, dynamic>;
    expect(saved['imsak']['on'], isFalse);

    await tester.tap(find.text('Aylık Takvim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('10 Mar'), findsOneWidget);
  });
}
