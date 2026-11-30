import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/decor.dart';
import 'core/format.dart';
import 'core/theme.dart';
import 'features/city_screen.dart';
import 'features/home_screen.dart';
import 'features/library_screen.dart';
import 'features/settings_screen.dart';
import 'features/times_screen.dart';
import 'l10n/app_localizations.dart';
import 'notifications/alarm_service.dart';
import 'state/providers.dart';

class VakitApp extends ConsumerWidget {
  const VakitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return MaterialApp(
      onGenerateTitle: (c) => c.l.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (s.theme) { 'light' => ThemeMode.light, 'dark' => ThemeMode.dark, _ => ThemeMode.system },
      locale: Locale(s.locale),
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SplashScreen(),
    );
  }
}

/// Short, calm logo fade after the native splash, then route by first-run state.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      final hasCity = ref.read(cityProvider) != null;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => hasCity ? const Shell() : const CityScreen(firstRun: true),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(curve),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const AppLogo(size: 112),
              const SizedBox(height: 20),
              Text(context.l.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 0.5,
                      )),
            ]),
          ),
        ),
      ),
    );
  }
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> with WidgetsBindingObserver {
  int _tab = 0;
  Timer? _debounce;
  Timer? _retry;
  String _day = ymd(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // ponytail: no connectivity package; retry every 2 min while offline + on resume.
    _retry = Timer.periodic(const Duration(minutes: 2), (_) => _refreshIfNeeded());
    WidgetsBinding.instance.addPostFrameCallback((_) => _askPermissionsOnce());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _retry?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    final today = ymd(DateTime.now());
    if (today != _day) {
      _day = today;
      ref.invalidate(verseProvider);
      ref.invalidate(hadithProvider);
      ref.invalidate(prayerProvider); // re-checks 30-day coverage, fetches if needed
      return;
    }
    final p = ref.read(prayerProvider);
    if (p.hasError || (p.value?.offline ?? false)) ref.read(prayerProvider.notifier).refresh();
    if (ref.read(verseProvider).hasError || (ref.read(verseProvider).value?.fromPreviousDay ?? false)) {
      ref.invalidate(verseProvider);
    }
    if (ref.read(hadithProvider).hasError || (ref.read(hadithProvider).value?.fromPreviousDay ?? false)) {
      ref.invalidate(hadithProvider);
    }
  }

  Future<void> _askPermissionsOnce() async {
    final store = ref.read(storeProvider);
    if (store.read('perm_asked') == true || !mounted) return;
    await store.write('perm_asked', true);
    if (!mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: Text(c.l.permTitle),
        content: Text(c.l.permBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.permLater)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l.permAllow)),
        ],
      ),
    );
    if (go == true) {
      await AlarmService.instance.requestPermissions();
      _scheduleAlarms();
    }
  }

  void _scheduleAlarms() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      final days = ref.read(prayerProvider).value?.days;
      final city = ref.read(cityProvider);
      if (days == null || days.isEmpty || city == null || !mounted) return;
      AlarmService.instance.reschedule(
        days: days,
        alarms: ref.read(alarmsProvider),
        cityName: city.name,
        texts: alarmTexts(context.l),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(prayerProvider, (_, next) {
      if (next.hasValue) _scheduleAlarms();
    });
    ref.listen(alarmsProvider, (_, _) => _scheduleAlarms());
    ref.listen(settingsProvider.select((s) => s.locale), (_, _) => _scheduleAlarms());

    final l = context.l;
    return Scaffold(
      body: IndexedStack(index: _tab, children: const [HomeScreen(), TimesScreen(), LibraryScreen(), SettingsScreen()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.navHome),
          NavigationDestination(
              icon: const Icon(Icons.access_time), selectedIcon: const Icon(Icons.access_time_filled), label: l.navTimes),
          NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: l.navLibrary),
          NavigationDestination(
              icon: const Icon(Icons.tune_outlined), selectedIcon: const Icon(Icons.tune), label: l.navSettings),
        ],
      ),
    );
  }
}

AlarmTexts alarmTexts(AppLocalizations l) => (
      name: (p) => prayerName(l, p),
      atTimeTitle: (p, city) => l.notifAtTitle(prayerName(l, p)),
      atTimeBody: (p, city) => l.notifAtBody(city, prayerName(l, p)),
      preTitle: (p, n) => l.notifPreTitle(prayerName(l, p), n),
      channelEzan: l.soundEzan,
      channelChime: l.soundChime,
      channelSystem: l.soundSystem,
      channelVibrate: l.soundVibrate,
      channelSilent: l.soundSilent,
    );
