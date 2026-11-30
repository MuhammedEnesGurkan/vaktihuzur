import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

String prayerName(AppLocalizations l, Prayer p) => switch (p) {
      Prayer.imsak => l.prayerImsak,
      Prayer.gunes => l.prayerGunes,
      Prayer.ogle => l.prayerOgle,
      Prayer.ikindi => l.prayerIkindi,
      Prayer.aksam => l.prayerAksam,
      Prayer.yatsi => l.prayerYatsi,
    };

IconData prayerIcon(Prayer p) => switch (p) {
      Prayer.imsak => Icons.nights_stay_outlined,
      Prayer.gunes => Icons.wb_twilight_outlined,
      Prayer.ogle => Icons.light_mode_outlined,
      Prayer.ikindi => Icons.wb_sunny_outlined,
      Prayer.aksam => Icons.brightness_4_outlined,
      Prayer.yatsi => Icons.bedtime_outlined,
    };

String two(int n) => n.toString().padLeft(2, '0');

/// [wall] is the city's wall-clock time stored as a UTC DateTime (see PrayerDay.local).
String hhmm(DateTime wall) => '${two(wall.hour)}:${two(wall.minute)}';

String countdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

String hijriText(AppLocalizations l, PrayerDay d) =>
    '${d.hijriDay} ${l.hijriMonths.split(',')[d.hijriMonth - 1]} ${d.hijriYear}';

String gregorianText(String locale, String ymd, {String pattern = 'd MMMM y EEEE'}) =>
    DateFormat(pattern, locale).format(DateTime.parse(ymd));

String collectionName(AppLocalizations l, String c) => switch (c) {
      'bukhari' => l.collectionBukhari,
      'muslim' => l.collectionMuslim,
      'nawawi' => l.collectionNawawi,
      _ => c,
    };

/// Turkish surah names (index = surah number - 1).
const surahNamesTr = [
  'Fâtiha', 'Bakara', 'Âl-i İmrân', 'Nisâ', 'Mâide', 'En\'âm', 'A\'râf', 'Enfâl', 'Tevbe', 'Yûnus',
  'Hûd', 'Yûsuf', 'Ra\'d', 'İbrâhîm', 'Hicr', 'Nahl', 'İsrâ', 'Kehf', 'Meryem', 'Tâhâ',
  'Enbiyâ', 'Hac', 'Mü\'minûn', 'Nûr', 'Furkân', 'Şuarâ', 'Neml', 'Kasas', 'Ankebût', 'Rûm',
  'Lokmân', 'Secde', 'Ahzâb', 'Sebe\'', 'Fâtır', 'Yâsîn', 'Sâffât', 'Sâd', 'Zümer', 'Mü\'min',
  'Fussilet', 'Şûrâ', 'Zuhruf', 'Duhân', 'Câsiye', 'Ahkâf', 'Muhammed', 'Fetih', 'Hucurât', 'Kâf',
  'Zâriyât', 'Tûr', 'Necm', 'Kamer', 'Rahmân', 'Vâkıa', 'Hadîd', 'Mücâdele', 'Haşr', 'Mümtehine',
  'Saf', 'Cuma', 'Münâfikûn', 'Teğâbün', 'Talâk', 'Tahrîm', 'Mülk', 'Kalem', 'Hâkka', 'Meâric',
  'Nûh', 'Cin', 'Müzzemmil', 'Müddessir', 'Kıyâme', 'İnsân', 'Mürselât', 'Nebe\'', 'Nâziât', 'Abese',
  'Tekvîr', 'İnfitâr', 'Mutaffifîn', 'İnşikâk', 'Bürûc', 'Târık', 'A\'lâ', 'Gâşiye', 'Fecr', 'Beled',
  'Şems', 'Leyl', 'Duhâ', 'İnşirâh', 'Tîn', 'Alak', 'Kadir', 'Beyyine', 'Zilzâl', 'Âdiyât',
  'Kâria', 'Tekâsür', 'Asr', 'Hümeze', 'Fîl', 'Kureyş', 'Mâûn', 'Kevser', 'Kâfirûn', 'Nasr',
  'Tebbet', 'İhlâs', 'Felak', 'Nâs',
];

String surahName(String locale, Ayah a) => locale == 'tr' ? surahNamesTr[a.surah - 1] : a.surahName;
