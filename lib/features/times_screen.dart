import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import 'alarm_sheet.dart';

class TimesScreen extends ConsumerStatefulWidget {
  const TimesScreen({super.key});
  @override
  ConsumerState<TimesScreen> createState() => _TimesScreenState();
}

class _TimesScreenState extends ConsumerState<TimesScreen> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final prayer = ref.watch(prayerProvider);
    final city = ref.watch(cityProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navTimes, style: const TextStyle(fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(alignment: Alignment.centerLeft, child: Text(city?.name ?? '', style: Theme.of(context).textTheme.bodyMedium)),
          ),
        ),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.comfortable),
            segments: [
              ButtonSegment(value: false, label: Text(l.daily), icon: const Icon(Icons.today_outlined)),
              ButtonSegment(value: true, label: Text(l.monthly), icon: const Icon(Icons.calendar_month_outlined)),
            ],
            selected: {_monthly},
            onSelectionChanged: (s) => setState(() => _monthly = s.first),
          ),
        ),
        Expanded(
          child: prayer.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => _Message(l.noData, onRetry: () => ref.read(prayerProvider.notifier).refresh()),
            data: (s) {
              final now = (ref.watch(clockProvider).value ?? DateTime.now()).toUtc();
              final today = cityToday(s.days, now);
              if (today == null) return _Message(l.noTodayData, onRetry: () => ref.read(prayerProvider.notifier).refresh());
              return RefreshIndicator(
                onRefresh: () => ref.read(prayerProvider.notifier).refresh(),
                child: _monthly ? _Monthly(days: s.days, today: today) : _Daily(day: today, days: s.days),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _Daily extends ConsumerWidget {
  const _Daily({required this.day, required this.days});
  final PrayerDay day;
  final List<PrayerDay> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final alarms = ref.watch(alarmsProvider);
    final now = (ref.watch(clockProvider).value ?? DateTime.now()).toUtc();
    final next = nextPrayer(days, now);
    final locale = ref.watch(settingsProvider).locale;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
      Text('${gregorianText(locale, day.date)} · ${hijriText(l, day)}', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 10),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            for (final p in Prayer.values)
              () {
                final isNext = next?.day.date == day.date && next?.prayer == p;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: ListTile(
                    tileColor: isNext ? cs.primaryContainer : null,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    contentPadding: const EdgeInsets.only(left: 14, right: 6),
                    onTap: () => showAlarmSheet(context, p),
                    leading: Icon(prayerIcon(p), color: cs.secondary),
                    title: Text(prayerName(l, p),
                        style: TextStyle(fontWeight: isNext ? FontWeight.w700 : FontWeight.w500, fontSize: 17)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(hhmm(day.local(p)),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          )),
                      const SizedBox(width: 8),
                      Switch(
                        value: alarms[p]!.enabled,
                        onChanged: (v) => ref.read(alarmsProvider.notifier).set(p, alarms[p]!.copyWith(enabled: v)),
                      ),
                    ]),
                  ),
                );
              }(),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Icon(Icons.info_outline, size: 16, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(child: Text(l.alarmTapHint, style: Theme.of(context).textTheme.bodySmall)),
      ]),
    ]);
  }
}

class _Monthly extends ConsumerWidget {
  const _Monthly({required this.days, required this.today});
  final List<PrayerDay> days;
  final PrayerDay today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final locale = ref.watch(settingsProvider).locale;
    final from = days.indexWhere((d) => d.date == today.date);
    final rows = days.sublist(from, (from + 30).clamp(0, days.length));
    const timeStyle = TextStyle(fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]);

    Widget row(List<Widget> cells, {Color? color, bool bold = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: DefaultTextStyle.merge(
            style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
            child: Row(children: [
              SizedBox(width: 74, child: cells.first),
              for (final c in cells.skip(1)) Expanded(child: Center(child: c)),
            ]),
          ),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 24), children: [
      row([
        Text(l.date, style: const TextStyle(fontSize: 12)),
        for (final p in Prayer.values) FittedBox(child: Text(prayerName(l, p), style: const TextStyle(fontSize: 12))),
      ], bold: true),
      for (final d in rows)
        row([
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(gregorianText(locale, d.date, pattern: 'd MMM EEE'), style: const TextStyle(fontSize: 13)),
            Text('${d.hijriDay} ${l.hijriMonths.split(',')[d.hijriMonth - 1]}',
                style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant), overflow: TextOverflow.ellipsis),
          ]),
          for (final p in Prayer.values) Text(hhmm(d.local(p)), style: timeStyle),
        ], color: d.date == today.date ? gold.withValues(alpha: 0.22) : null, bold: d.date == today.date),
    ]);
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {required this.onRetry});
  final String text;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: Text(context.l.retry)),
          ]),
        ),
      );
}
