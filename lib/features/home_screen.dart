import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/decor.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';
import 'alarm_sheet.dart';
import 'city_screen.dart';
import 'content_cards.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayer = ref.watch(prayerProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(verseProvider);
        ref.invalidate(hadithProvider);
        await ref.read(prayerProvider.notifier).refresh();
      },
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Header(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (prayer.value?.offline ?? false) ...[
                _OfflineBanner(fetchedAt: prayer.value!.fetchedAt),
                const SizedBox(height: 12),
              ],
              const VerseCard(),
              const SizedBox(height: 16),
              const HadithCard(),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    final city = ref.watch(cityProvider);
    final prayer = ref.watch(prayerProvider);
    final locale = ref.watch(settingsProvider).locale;
    final now = (ref.watch(clockProvider).value ?? DateTime.now()).toUtc();
    final days = prayer.value?.days ?? const <PrayerDay>[];
    final today = cityToday(days, now);
    final next = nextPrayer(days, now);
    const onHeader = Colors.white;

    return Column(children: [
      HeaderBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 56),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const AppLogo(size: 30),
                const SizedBox(width: 10),
                Text(l.appTitle, style: tt.titleMedium?.copyWith(color: onHeader, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 18),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CityScreen())),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.location_on, color: onHeader, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        [city?.name, city?.country].whereType<String>().where((s) => s.isNotEmpty).join(', '),
                        style: tt.titleLarge?.copyWith(color: onHeader, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: onHeader),
                  ]),
                ),
              ),
              if (today != null) ...[
                const SizedBox(height: 6),
                _iconText(Icons.calendar_today_outlined, gregorianText(locale, today.date), tt),
                const SizedBox(height: 2),
                _iconText(Icons.nightlight_outlined, hijriText(l, today), tt),
              ],
            ]),
          ),
        ),
      ),
      Transform.translate(
        offset: const Offset(0, -36),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            prayer.when(
              loading: () => const _Loading(),
              error: (_, _) => _ErrorCard(message: l.noData, onRetry: () => ref.read(prayerProvider.notifier).refresh()),
              data: (_) => today == null || next == null
                  ? _ErrorCard(message: l.noTodayData, onRetry: () => ref.read(prayerProvider.notifier).refresh())
                  : Column(children: [
                      _NextPrayerCard(prayer: next.prayer, left: next.at.difference(now)),
                      const SizedBox(height: 12),
                      _PrayerRow(day: today, next: next.day.date == today.date ? next.prayer : null),
                    ]),
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _iconText(IconData i, String t, TextTheme tt) => Row(children: [
        Icon(i, size: 15, color: Colors.white70),
        const SizedBox(width: 6),
        Text(t, style: tt.bodyMedium?.copyWith(color: Colors.white70)),
      ]);
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({required this.prayer, required this.left});
  final Prayer prayer;
  final Duration left;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: false,
      label: '${l.nextPrayer}: ${prayerName(l, prayer)}, ${l.timeLeft}: ${countdown(left)}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
        decoration: BoxDecoration(
          color: emeraldDeep,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: gold.withValues(alpha: 0.35)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: ExcludeSemantics(
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
              child: CustomPaint(painter: MosquePainter(cream)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.nextPrayer, style: tt.labelMedium?.copyWith(color: gold)),
                Text(prayerName(l, prayer),
                    style: tt.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
            ),
            Container(width: 1, height: 44, color: Colors.white24),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(children: [
                const Icon(Icons.schedule, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(l.timeLeft, style: tt.labelMedium?.copyWith(color: Colors.white70)),
              ]),
              Text(countdown(left),
                  style: tt.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _PrayerRow extends ConsumerWidget {
  const _PrayerRow({required this.day, required this.next});
  final PrayerDay day;
  final Prayer? next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmsProvider);
    final cs = Theme.of(context).colorScheme;
    final l = context.l;
    return Row(
      children: [
        for (final p in Prayer.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Material(
                color: p == next ? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2B5A48) : emerald) : cs.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: p == next ? Colors.transparent : cs.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => showAlarmSheet(context, p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(children: [
                      Icon(prayerIcon(p), size: 20, color: p == next ? gold : cs.secondary),
                      const SizedBox(height: 4),
                      FittedBox(
                        child: Text(prayerName(l, p),
                            style: TextStyle(fontSize: 12, color: p == next ? Colors.white : cs.onSurface)),
                      ),
                      const SizedBox(height: 2),
                      Text(hhmm(day.local(p)),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p == next ? Colors.white : cs.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          )),
                      const SizedBox(height: 2),
                      Icon(
                        alarms[p]!.enabled ? Icons.notifications_active : Icons.notifications_off_outlined,
                        size: 13,
                        semanticLabel: alarms[p]!.enabled ? l.alarmEnabled : l.soundSilent,
                        color: p == next ? Colors.white70 : cs.onSurfaceVariant.withValues(alpha: alarms[p]!.enabled ? 1 : 0.5),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.fetchedAt});
  final DateTime? fetchedAt;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final when = fetchedAt == null ? '-' : DateFormat('d MMM HH:mm', Localizations.localeOf(context).languageCode).format(fetchedAt!);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: gold.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(Icons.cloud_off_outlined, size: 18, color: cs.onSurface),
        const SizedBox(width: 10),
        Expanded(child: Text(context.l.offlineBanner(when), style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Card(
        child: SizedBox(height: 150, child: Center(child: CircularProgressIndicator())),
      );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Icon(Icons.cloud_off_outlined, size: 36, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: Text(context.l.retry)),
          ]),
        ),
      );
}
