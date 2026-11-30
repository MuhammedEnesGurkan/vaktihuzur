// Runs the real app on a device/emulator against the live free APIs:
//   adb shell pm clear com.vakithuzur.app && flutter test integration_test -d <device>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vakit_huzur/main.dart' as app;

Future<void> pumpUntil(WidgetTester t, Finder f, {int seconds = 30}) async {
  for (var i = 0; i < seconds * 4; i++) {
    await t.pump(const Duration(milliseconds: 250));
    if (f.evaluate().isNotEmpty) return;
  }
  fail('timed out waiting for $f');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first run: pick city -> live prayer times, verse and hadith', (t) async {
    app.main();
    // Expects a fresh install (adb shell pm clear com.vakithuzur.app): city picker first.
    await pumpUntil(t, find.text('Ankara'));
    await t.tap(find.text('Ankara'));
    await pumpUntil(t, find.text('Sıradaki Namaz'));
    // Permission explanation dialog (first run only)
    if (find.text('Şimdi değil').evaluate().isNotEmpty) {
      await t.tap(find.text('Şimdi değil'));
      await t.pump(const Duration(seconds: 1));
    }
    for (final n in ['İmsak', 'Güneş', 'Öğle', 'İkindi', 'Akşam', 'Yatsı']) {
      expect(find.text(n), findsWidgets);
    }
    expect(find.textContaining(RegExp(r'^\d{2}:\d{2}:\d{2}$')), findsOneWidget);
    await pumpUntil(t, find.textContaining('Diyanet İşleri (AlQuran Cloud)'));

    // Monthly calendar has ~30 rows of cached days
    await t.tap(find.text('Namaz Vakitleri'));
    await t.pumpAndSettle();
    await t.tap(find.text('Aylık Takvim'));
    await t.pumpAndSettle();
    expect(find.text('Tarih'), findsOneWidget);
  });
}
