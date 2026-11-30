import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/models.dart';
import '../state/providers.dart';

Future<void> showAlarmSheet(BuildContext context, Prayer p) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _AlarmSheet(prayer: p),
    );

class _AlarmSheet extends ConsumerWidget {
  const _AlarmSheet({required this.prayer});
  final Prayer prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    final a = ref.watch(alarmsProvider)[prayer]!;
    void set(AlarmSetting n) => ref.read(alarmsProvider.notifier).set(prayer, n);

    final sounds = {
      AlarmSound.ezan: (l.soundEzan, Icons.mosque_outlined),
      AlarmSound.chime: (l.soundChime, Icons.notifications_active_outlined),
      AlarmSound.system: (l.soundSystem, Icons.notifications_outlined),
      AlarmSound.vibrate: (l.soundVibrate, Icons.vibration),
      AlarmSound.silent: (l.soundSilent, Icons.notifications_paused_outlined),
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.alarmFor(prayerName(l, prayer)), style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.alarmEnabled),
            value: a.enabled,
            onChanged: (v) => set(a.copyWith(enabled: v)),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: a.enabled ? 1 : 0.4,
            child: IgnorePointer(
              ignoring: !a.enabled,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 8),
                Text(l.alarmSound, style: tt.titleSmall),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final e in sounds.entries)
                    ChoiceChip(
                      avatar: Icon(e.value.$2, size: 18),
                      label: Text(e.value.$1),
                      selected: a.sound == e.key,
                      onSelected: (_) => set(a.copyWith(sound: e.key)),
                    ),
                ]),
                if (Platform.isIOS && a.sound == AlarmSound.ezan) ...[
                  const SizedBox(height: 8),
                  Text(l.iosSoundNote, style: tt.bodySmall),
                ],
                const SizedBox(height: 20),
                Text(l.preAlert, style: tt.titleSmall),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final m in const [0, 5, 10, 15, 30])
                    ChoiceChip(
                      label: Text(m == 0 ? l.preNone : l.minutesBefore(m)),
                      selected: a.preMinutes == m,
                      onSelected: (_) => set(a.copyWith(preMinutes: m)),
                    ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
