import 'dart:io' show Platform;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/models.dart';

/// One notification to schedule.
class AlarmEvent {
  final Prayer prayer;
  final DateTime at; // UTC instant
  final int preMinutes; // 0 = the prayer time itself
  final AlarmSound sound;
  const AlarmEvent(this.prayer, this.at, this.preMinutes, this.sound);
}

/// Pure: which notifications should exist from now on. Capped because iOS keeps at
/// most 64 pending local notifications; Android has a soft per-app alarm cap (~500).
List<AlarmEvent> buildAlarmEvents(
  List<PrayerDay> days,
  Map<Prayer, AlarmSetting> alarms,
  DateTime nowUtc, {
  required int limit,
}) {
  final out = <AlarmEvent>[];
  for (final d in days) {
    for (final p in Prayer.values) {
      final a = alarms[p]!;
      if (!a.enabled) continue;
      final t = d.times[p]!;
      if (a.preMinutes > 0) {
        final pre = t.subtract(Duration(minutes: a.preMinutes));
        if (pre.isAfter(nowUtc)) out.add(AlarmEvent(p, pre, a.preMinutes, AlarmSound.system));
      }
      if (t.isAfter(nowUtc)) out.add(AlarmEvent(p, t, 0, a.sound));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(limit).toList();
}

/// Texts are passed in so this layer stays free of BuildContext/localisation.
typedef AlarmTexts = ({
  String Function(Prayer) name,
  String Function(Prayer p, String city) atTimeTitle,
  String Function(Prayer p, String city) atTimeBody,
  String Function(Prayer p, int minutes) preTitle,
  String channelEzan,
  String channelChime,
  String channelSystem,
  String channelVibrate,
  String channelSilent,
});

class AlarmService {
  AlarmService._();
  static final instance = AlarmService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _chEzan = 'prayer_ezan_v1';
  static const _chChime = 'prayer_chime_v1';
  static const _chSystem = 'prayer_system_v1';
  static const _chVibrate = 'prayer_vibrate_v1';
  static const _chSilent = 'prayer_silent_v1';

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_ready || kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // Ask later, after explaining why (see requestPermissions).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _ready = true;
  }

  Future<void> _createChannels(AlarmTexts t) async {
    final a = _android;
    if (a == null) return;
    // Android fixes sound per channel, hence one channel per sound mode.
    await a.createNotificationChannel(AndroidNotificationChannel(_chEzan, t.channelEzan,
        importance: Importance.max, sound: const RawResourceAndroidNotificationSound('ezan')));
    await a.createNotificationChannel(AndroidNotificationChannel(_chChime, t.channelChime,
        importance: Importance.high, sound: const RawResourceAndroidNotificationSound('chime')));
    await a.createNotificationChannel(AndroidNotificationChannel(_chSystem, t.channelSystem, importance: Importance.high));
    await a.createNotificationChannel(AndroidNotificationChannel(_chVibrate, t.channelVibrate,
        importance: Importance.high, playSound: false));
    await a.createNotificationChannel(AndroidNotificationChannel(_chSilent, t.channelSilent,
        importance: Importance.low, playSound: false, enableVibration: false));
  }

  /// Notification permission (Android 13+ / iOS) and exact alarms (Android 12+).
  /// Returns whether notifications are allowed.
  Future<bool> requestPermissions() async {
    await init();
    if (Platform.isIOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, sound: true, badge: false) ??
          false;
    }
    final a = _android!;
    final ok = await a.requestNotificationsPermission() ?? true;
    if (ok && !(await a.canScheduleExactNotifications() ?? true)) {
      await a.requestExactAlarmsPermission(); // opens system "Alarms & reminders" page
    }
    return ok;
  }

  Future<({bool notifications, bool exact})> status() async {
    await init();
    if (Platform.isAndroid) {
      final a = _android!;
      return (
        notifications: await a.areNotificationsEnabled() ?? false,
        exact: await a.canScheduleExactNotifications() ?? false,
      );
    }
    final s = await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.checkPermissions();
    return (notifications: s?.isEnabled ?? false, exact: true);
  }

  /// Cancels everything and schedules the next notifications. Called on app start,
  /// city/settings/alarm change and after new prayer data arrives. Android reboot is
  /// covered by the plugin's ScheduledNotificationBootReceiver (absolute UTC instants,
  /// so device time-zone changes do not shift them).
  Future<int> reschedule({
    required List<PrayerDay> days,
    required Map<Prayer, AlarmSetting> alarms,
    required String cityName,
    required AlarmTexts texts,
  }) async {
    await init();
    if (!_ready) return 0;
    await _createChannels(texts);
    await _plugin.cancelAll();

    final exact = Platform.isAndroid ? (await _android!.canScheduleExactNotifications() ?? false) : true;
    final events = buildAlarmEvents(days, alarms, DateTime.now().toUtc(), limit: Platform.isIOS ? 60 : 300);

    var id = 0;
    for (final e in events) {
      final isPre = e.preMinutes > 0;
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(e.at, tz.UTC),
        title: isPre ? texts.preTitle(e.prayer, e.preMinutes) : texts.atTimeTitle(e.prayer, cityName),
        body: isPre ? cityName : texts.atTimeBody(e.prayer, cityName),
        notificationDetails: _details(e.sound, texts),
        androidScheduleMode:
            exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    return events.length;
  }

  NotificationDetails _details(AlarmSound s, AlarmTexts t) {
    final (id, name) = switch (s) {
      AlarmSound.ezan => (_chEzan, t.channelEzan),
      AlarmSound.chime => (_chChime, t.channelChime),
      AlarmSound.system => (_chSystem, t.channelSystem),
      AlarmSound.vibrate => (_chVibrate, t.channelVibrate),
      AlarmSound.silent => (_chSilent, t.channelSilent),
    };
    final loud = s != AlarmSound.silent && s != AlarmSound.vibrate;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        name,
        importance: s == AlarmSound.silent ? Importance.low : Importance.high,
        priority: s == AlarmSound.silent ? Priority.low : Priority.high,
        category: AndroidNotificationCategory.reminder,
        color: const Color(0xFF145C46),
      ),
      // iOS allows only < 30 s bundled sounds: ezan and chime both use the short chime.
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: loud,
        sound: (s == AlarmSound.ezan || s == AlarmSound.chime) ? 'chime.wav' : null,
      ),
    );
  }
}
