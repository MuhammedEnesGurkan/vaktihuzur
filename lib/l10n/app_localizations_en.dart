// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vakit-i Huzur';

  @override
  String get navHome => 'Home';

  @override
  String get navTimes => 'Prayer Times';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get prayerImsak => 'Fajr';

  @override
  String get prayerGunes => 'Sunrise';

  @override
  String get prayerOgle => 'Dhuhr';

  @override
  String get prayerIkindi => 'Asr';

  @override
  String get prayerAksam => 'Maghrib';

  @override
  String get prayerYatsi => 'Isha';

  @override
  String get nextPrayer => 'Next Prayer';

  @override
  String get timeLeft => 'Time Left';

  @override
  String get verseOfDay => 'Verse of the Day';

  @override
  String get hadithOfDay => 'Hadith of the Day';

  @override
  String verseRef(String surah, int ayah) {
    return 'Surah $surah, Verse $ayah';
  }

  @override
  String translationBy(String name) {
    return 'Translation: $name (AlQuran Cloud)';
  }

  @override
  String get collectionBukhari => 'Sahih al-Bukhari';

  @override
  String get collectionMuslim => 'Sahih Muslim';

  @override
  String get collectionNawawi => 'Forty Hadith (Nawawi)';

  @override
  String hadithNumber(int n) {
    return 'Hadith no. $n';
  }

  @override
  String get hadithDataset => 'Turkish text: hadith-api open dataset';

  @override
  String get gradeLabel => 'Grade';

  @override
  String get sahihCollection => 'Sahih collection';

  @override
  String get previousDayNotice =>
      'Offline: today\'s content could not be loaded, showing the last saved one.';

  @override
  String offlineBanner(String date) {
    return 'Offline – showing saved times. Last update: $date';
  }

  @override
  String get noData =>
      'Could not load prayer times. Check your connection and try again.';

  @override
  String get noTodayData =>
      'No saved times for today. Connect to the internet to update.';

  @override
  String get contentError => 'Content could not be loaded right now.';

  @override
  String get retry => 'Retry';

  @override
  String get share => 'Share';

  @override
  String get favorite => 'Add to favourites';

  @override
  String get unfavorite => 'Remove from favourites';

  @override
  String get daily => 'Daily Times';

  @override
  String get monthly => 'Monthly Calendar';

  @override
  String get alarmSettings => 'Alarm Settings';

  @override
  String alarmFor(String prayer) {
    return '$prayer alarm';
  }

  @override
  String get alarmEnabled => 'Notify at prayer time';

  @override
  String get alarmSound => 'Alert type';

  @override
  String get soundEzan => 'Adhan';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundSystem => 'Notification sound';

  @override
  String get soundVibrate => 'Vibrate';

  @override
  String get soundSilent => 'Silent notification';

  @override
  String get preAlert => 'Early reminder';

  @override
  String get preNone => 'None';

  @override
  String minutesBefore(int n) {
    return '$n min before';
  }

  @override
  String get iosSoundNote =>
      'iOS limits notification sounds to 30 seconds; a short chime plays instead of the adhan.';

  @override
  String get alarmTapHint => 'Tap a prayer for detailed alarm settings.';

  @override
  String get citySelectTitle => 'Choose Your City';

  @override
  String get citySelectSubtitle =>
      'Select the city you are in to see prayer times.';

  @override
  String get useLocation => 'Use My Location';

  @override
  String get useLocationDesc => 'Detect your city automatically.';

  @override
  String get allow => 'Allow';

  @override
  String get searchCity => 'Search city or district';

  @override
  String get popularCities => 'Popular Cities';

  @override
  String get searchResults => 'Results';

  @override
  String get noResults => 'No results.';

  @override
  String get locationDenied =>
      'Location permission denied. You can search for your city instead.';

  @override
  String get locationOff =>
      'Location services are off. Turn them on or search for your city.';

  @override
  String get searchError => 'Search failed. Check your internet connection.';

  @override
  String get settingsCity => 'City';

  @override
  String get settingsMethod => 'Calculation method';

  @override
  String methodAuto(String name) {
    return 'Automatic – $name';
  }

  @override
  String get settingsSchool => 'Asr calculation';

  @override
  String get schoolStandard => 'Standard (Shafi\'i)';

  @override
  String get schoolHanafi => 'Hanafi';

  @override
  String get settingsHighLat => 'High latitude rule';

  @override
  String get highLatAngle => 'Angle based';

  @override
  String get highLatMidnight => 'Middle of the night';

  @override
  String get highLatSeventh => 'One seventh of the night';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notification permissions';

  @override
  String get notifAllowed => 'Notifications on';

  @override
  String get notifDenied => 'Notifications off';

  @override
  String get exactDenied =>
      'No exact alarm permission; notifications may be a few minutes late.';

  @override
  String get requestPermissions => 'Request permissions';

  @override
  String get settingsAbout => 'Sources and licences';

  @override
  String get aboutBody =>
      'Prayer times: AlAdhan API (Diyanet method for Türkiye).\nQuran and translation: AlQuran Cloud API – Diyanet translation.\nHadith: fawazahmed0/hadith-api (Unlicense) – Turkish translation.\nCity search: Open-Meteo Geocoding (GeoNames, CC BY 4.0).\nReverse geocoding: OpenStreetMap Nominatim (© OpenStreetMap contributors, ODbL).\nAdhan recording: Wikimedia Commons \"Adhan.ogg\" (CC0).\nArabic font: Amiri (SIL Open Font License).\nTimes are calculated and may differ from official calendars by a few minutes.';

  @override
  String get permTitle => 'Prayer notifications';

  @override
  String get permBody =>
      'Notification permission is needed to remind you at prayer times. On Android the \"Alarms & reminders\" permission is also requested so reminders arrive on time. You can change these anytime in Settings.';

  @override
  String get permAllow => 'Continue';

  @override
  String get permLater => 'Not now';

  @override
  String get librarySubtitle => 'Links to trusted, official sources';

  @override
  String get reviewBook => 'View Book';

  @override
  String get favorites => 'My Favourites';

  @override
  String get noFavorites => 'No favourites yet.';

  @override
  String get linkNote =>
      'Links open in your browser; the app downloads no files.';

  @override
  String get openFailed => 'Could not open the link.';

  @override
  String notifAtTitle(String prayer) {
    return '$prayer time';
  }

  @override
  String notifAtBody(String city, String prayer) {
    return 'It is now $prayer time in $city.';
  }

  @override
  String notifPreTitle(String prayer, int n) {
    return '$n minutes until $prayer';
  }

  @override
  String get hijriMonths =>
      'Muharram,Safar,Rabi al-Awwal,Rabi al-Thani,Jumada al-Ula,Jumada al-Akhirah,Rajab,Sha\'ban,Ramadan,Shawwal,Dhu al-Qadah,Dhu al-Hijjah';

  @override
  String get today => 'Today';

  @override
  String get date => 'Date';

  @override
  String get currentLocation => 'Current location';

  @override
  String get change => 'Change';

  @override
  String get fullText => 'Full text';

  @override
  String get encyclopedia => 'Encyclopedia article';
}
