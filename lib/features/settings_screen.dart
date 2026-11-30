import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/prayer_api.dart';
import '../notifications/alarm_service.dart';
import '../state/providers.dart';
import 'city_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<T?> _pick<T>(BuildContext context, String title, Map<T, String> options, T current) => showDialog<T>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text(title),
          children: [
            RadioGroup<T>(
              groupValue: current,
              onChanged: (v) => Navigator.pop(c, v),
              child: Column(children: [
                for (final e in options.entries) RadioListTile<T>(value: e.key, title: Text(e.value)),
              ]),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(settingsProvider);
    final city = ref.watch(cityProvider);
    final method = ref.watch(methodProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final autoName = calculationMethods[defaultMethodFor(city?.countryCode ?? '')] ?? '';

    final schools = {0: l.schoolStandard, 1: l.schoolHanafi};
    final highLat = {3: l.highLatAngle, 1: l.highLatMidnight, 2: l.highLatSeventh};
    final themes = {'system': l.themeSystem, 'light': l.themeLight, 'dark': l.themeDark};
    const langs = {'tr': 'Türkçe', 'en': 'English'};

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings, style: const TextStyle(fontWeight: FontWeight.w600))),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        _Group(children: [
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(l.settingsCity),
            subtitle: Text(city == null ? '-' : '${city.name}, ${city.subtitle}'),
            trailing: Text(l.change),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CityScreen())),
          ),
        ]),
        _Group(children: [
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l.settingsMethod),
            subtitle: Text(s.method == null ? l.methodAuto(autoName) : calculationMethods[method] ?? '$method'),
            onTap: () async {
              // -1 = automatic (by country)
              final v = await _pick<int>(context, l.settingsMethod,
                  {-1: l.methodAuto(autoName), ...calculationMethods}, s.method ?? -1);
              if (v != null) notifier.update(s.copyWith(method: () => v == -1 ? null : v));
            },
          ),
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(l.settingsSchool),
            subtitle: Text(schools[s.school]!),
            onTap: () async {
              final v = await _pick(context, l.settingsSchool, schools, s.school);
              if (v != null) notifier.update(s.copyWith(school: v));
            },
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(l.settingsHighLat),
            subtitle: Text(highLat[s.highLatRule]!),
            onTap: () async {
              final v = await _pick(context, l.settingsHighLat, highLat, s.highLatRule);
              if (v != null) notifier.update(s.copyWith(highLatRule: v));
            },
          ),
        ]),
        _Group(children: [
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.settingsTheme),
            subtitle: Text(themes[s.theme]!),
            onTap: () async {
              final v = await _pick(context, l.settingsTheme, themes, s.theme);
              if (v != null) notifier.update(s.copyWith(theme: v));
            },
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.settingsLanguage),
            subtitle: Text(langs[s.locale] ?? s.locale),
            onTap: () async {
              final v = await _pick(context, l.settingsLanguage, langs, s.locale);
              if (v != null) notifier.update(s.copyWith(locale: v));
            },
          ),
        ]),
        const _Group(children: [_PermissionTile()]),
        _Group(children: [
          ExpansionTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.settingsAbout),
            shape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [Text(l.aboutBody, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6))],
          ),
        ]),
      ]),
    );
  }
}

class _PermissionTile extends StatefulWidget {
  const _PermissionTile();
  @override
  State<_PermissionTile> createState() => _PermissionTileState();
}

class _PermissionTileState extends State<_PermissionTile> {
  late Future<({bool notifications, bool exact})> _status = AlarmService.instance.status();
  // Permissions are changed in system settings: re-check whenever we come back.
  late final _life = AppLifecycleListener(
    onResume: () => setState(() => _status = AlarmService.instance.status()),
  );

  @override
  void initState() {
    super.initState();
    _life; // start listening
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FutureBuilder(
      future: _status,
      builder: (context, snap) {
        final s = snap.data;
        final ok = s != null && s.notifications && s.exact;
        return ListTile(
          leading: Icon(ok ? Icons.notifications_active_outlined : Icons.notifications_off_outlined),
          title: Text(l.settingsNotifications),
          subtitle: Text(s == null
              ? '…'
              : !s.notifications
                  ? l.notifDenied
                  : s.exact
                      ? l.notifAllowed
                      : l.exactDenied),
          trailing: ok
              ? null
              : TextButton(
                  onPressed: () async {
                    await AlarmService.instance.requestPermissions();
                    setState(() => _status = AlarmService.instance.status());
                  },
                  child: Text(l.requestPermissions),
                ),
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Card(clipBehavior: Clip.antiAlias, child: Column(children: children)),
      );
}
