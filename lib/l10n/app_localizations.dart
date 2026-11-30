import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vakit-i Huzur'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get navHome;

  /// No description provided for @navTimes.
  ///
  /// In tr, this message translates to:
  /// **'Namaz Vakitleri'**
  String get navTimes;

  /// No description provided for @navLibrary.
  ///
  /// In tr, this message translates to:
  /// **'Kütüphane'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navSettings;

  /// No description provided for @prayerImsak.
  ///
  /// In tr, this message translates to:
  /// **'İmsak'**
  String get prayerImsak;

  /// No description provided for @prayerGunes.
  ///
  /// In tr, this message translates to:
  /// **'Güneş'**
  String get prayerGunes;

  /// No description provided for @prayerOgle.
  ///
  /// In tr, this message translates to:
  /// **'Öğle'**
  String get prayerOgle;

  /// No description provided for @prayerIkindi.
  ///
  /// In tr, this message translates to:
  /// **'İkindi'**
  String get prayerIkindi;

  /// No description provided for @prayerAksam.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get prayerAksam;

  /// No description provided for @prayerYatsi.
  ///
  /// In tr, this message translates to:
  /// **'Yatsı'**
  String get prayerYatsi;

  /// No description provided for @nextPrayer.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki Namaz'**
  String get nextPrayer;

  /// No description provided for @timeLeft.
  ///
  /// In tr, this message translates to:
  /// **'Kalan Süre'**
  String get timeLeft;

  /// No description provided for @verseOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün Ayeti'**
  String get verseOfDay;

  /// No description provided for @hadithOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün Hadisi'**
  String get hadithOfDay;

  /// No description provided for @verseRef.
  ///
  /// In tr, this message translates to:
  /// **'{surah} Sûresi, {ayah}. Âyet'**
  String verseRef(String surah, int ayah);

  /// No description provided for @translationBy.
  ///
  /// In tr, this message translates to:
  /// **'Meal: {name} (AlQuran Cloud)'**
  String translationBy(String name);

  /// No description provided for @collectionBukhari.
  ///
  /// In tr, this message translates to:
  /// **'Sahîh-i Buhârî'**
  String get collectionBukhari;

  /// No description provided for @collectionMuslim.
  ///
  /// In tr, this message translates to:
  /// **'Sahîh-i Müslim'**
  String get collectionMuslim;

  /// No description provided for @collectionNawawi.
  ///
  /// In tr, this message translates to:
  /// **'Kırk Hadis (Nevevî)'**
  String get collectionNawawi;

  /// No description provided for @hadithNumber.
  ///
  /// In tr, this message translates to:
  /// **'Hadis no: {n}'**
  String hadithNumber(int n);

  /// No description provided for @hadithDataset.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe metin: hadith-api açık veri seti'**
  String get hadithDataset;

  /// No description provided for @gradeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sıhhat'**
  String get gradeLabel;

  /// No description provided for @sahihCollection.
  ///
  /// In tr, this message translates to:
  /// **'Sahih hadis külliyatı'**
  String get sahihCollection;

  /// No description provided for @previousDayNotice.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı: bugünün içeriği alınamadı, son kaydedilen gösteriliyor.'**
  String get previousDayNotice;

  /// No description provided for @offlineBanner.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı – kayıtlı vakitler gösteriliyor. Son güncelleme: {date}'**
  String offlineBanner(String date);

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Vakit verisi alınamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.'**
  String get noData;

  /// No description provided for @noTodayData.
  ///
  /// In tr, this message translates to:
  /// **'Bugüne ait kayıtlı vakit yok. Güncel vakitler için internete bağlanın.'**
  String get noTodayData;

  /// No description provided for @contentError.
  ///
  /// In tr, this message translates to:
  /// **'İçerik şu anda alınamadı.'**
  String get contentError;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @share.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get share;

  /// No description provided for @favorite.
  ///
  /// In tr, this message translates to:
  /// **'Favorilere ekle'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerden çıkar'**
  String get unfavorite;

  /// No description provided for @daily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Vakitler'**
  String get daily;

  /// No description provided for @monthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Takvim'**
  String get monthly;

  /// No description provided for @alarmSettings.
  ///
  /// In tr, this message translates to:
  /// **'Alarm Ayarları'**
  String get alarmSettings;

  /// No description provided for @alarmFor.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} alarmı'**
  String alarmFor(String prayer);

  /// No description provided for @alarmEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Vakitte bildirim'**
  String get alarmEnabled;

  /// No description provided for @alarmSound.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı türü'**
  String get alarmSound;

  /// No description provided for @soundEzan.
  ///
  /// In tr, this message translates to:
  /// **'Ezan sesi'**
  String get soundEzan;

  /// No description provided for @soundChime.
  ///
  /// In tr, this message translates to:
  /// **'Sesli uyarı'**
  String get soundChime;

  /// No description provided for @soundSystem.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim sesi'**
  String get soundSystem;

  /// No description provided for @soundVibrate.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get soundVibrate;

  /// No description provided for @soundSilent.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz bildirim'**
  String get soundSilent;

  /// No description provided for @preAlert.
  ///
  /// In tr, this message translates to:
  /// **'Ön hatırlatma'**
  String get preAlert;

  /// No description provided for @preNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get preNone;

  /// No description provided for @minutesBefore.
  ///
  /// In tr, this message translates to:
  /// **'{n} dk önce'**
  String minutesBefore(int n);

  /// No description provided for @iosSoundNote.
  ///
  /// In tr, this message translates to:
  /// **'iOS bildirim seslerini 30 saniyeyle sınırlar; ezan yerine kısa bir uyarı sesi çalar.'**
  String get iosSoundNote;

  /// No description provided for @alarmTapHint.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılı alarm ayarı için vakte dokunun.'**
  String get alarmTapHint;

  /// No description provided for @citySelectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şehrinizi Seçin'**
  String get citySelectTitle;

  /// No description provided for @citySelectSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Namaz vakitlerini görebilmek için bulunduğunuz şehri seçin.'**
  String get citySelectSubtitle;

  /// No description provided for @useLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konumumu Kullan'**
  String get useLocation;

  /// No description provided for @useLocationDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bulunduğunuz şehri otomatik olarak belirleyelim.'**
  String get useLocationDesc;

  /// No description provided for @allow.
  ///
  /// In tr, this message translates to:
  /// **'İzin Ver'**
  String get allow;

  /// No description provided for @searchCity.
  ///
  /// In tr, this message translates to:
  /// **'Şehir veya ilçe ara'**
  String get searchCity;

  /// No description provided for @popularCities.
  ///
  /// In tr, this message translates to:
  /// **'Popüler Şehirler'**
  String get popularCities;

  /// No description provided for @searchResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçlar'**
  String get searchResults;

  /// No description provided for @noResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı.'**
  String get noResults;

  /// No description provided for @locationDenied.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni verilmedi. Şehrinizi aramayla seçebilirsiniz.'**
  String get locationDenied;

  /// No description provided for @locationOff.
  ///
  /// In tr, this message translates to:
  /// **'Konum servisleri kapalı. Açın ya da şehrinizi arayın.'**
  String get locationOff;

  /// No description provided for @searchError.
  ///
  /// In tr, this message translates to:
  /// **'Arama yapılamadı. İnternet bağlantınızı kontrol edin.'**
  String get searchError;

  /// No description provided for @settingsCity.
  ///
  /// In tr, this message translates to:
  /// **'Şehir'**
  String get settingsCity;

  /// No description provided for @settingsMethod.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplama yöntemi'**
  String get settingsMethod;

  /// No description provided for @methodAuto.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik – {name}'**
  String methodAuto(String name);

  /// No description provided for @settingsSchool.
  ///
  /// In tr, this message translates to:
  /// **'İkindi hesabı'**
  String get settingsSchool;

  /// No description provided for @schoolStandard.
  ///
  /// In tr, this message translates to:
  /// **'Standart (Diyanet, Şâfiî)'**
  String get schoolStandard;

  /// No description provided for @schoolHanafi.
  ///
  /// In tr, this message translates to:
  /// **'Hanefî (asr-ı sânî)'**
  String get schoolHanafi;

  /// No description provided for @settingsHighLat.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek enlem kuralı'**
  String get settingsHighLat;

  /// No description provided for @highLatAngle.
  ///
  /// In tr, this message translates to:
  /// **'Açı bazlı'**
  String get highLatAngle;

  /// No description provided for @highLatMidnight.
  ///
  /// In tr, this message translates to:
  /// **'Gece yarısı'**
  String get highLatMidnight;

  /// No description provided for @highLatSeventh.
  ///
  /// In tr, this message translates to:
  /// **'Gecenin yedide biri'**
  String get highLatSeventh;

  /// No description provided for @settingsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izinleri'**
  String get settingsNotifications;

  /// No description provided for @notifAllowed.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler açık'**
  String get notifAllowed;

  /// No description provided for @notifDenied.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı'**
  String get notifDenied;

  /// No description provided for @exactDenied.
  ///
  /// In tr, this message translates to:
  /// **'Tam zamanlı alarm izni yok; bildirimler birkaç dakika gecikebilir.'**
  String get exactDenied;

  /// No description provided for @requestPermissions.
  ///
  /// In tr, this message translates to:
  /// **'İzinleri iste'**
  String get requestPermissions;

  /// No description provided for @settingsAbout.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar ve lisanslar'**
  String get settingsAbout;

  /// No description provided for @aboutBody.
  ///
  /// In tr, this message translates to:
  /// **'Namaz vakitleri: AlAdhan API (Türkiye için Diyanet yöntemi).\nKur\'an ve meal: AlQuran Cloud API – Diyanet İşleri meali.\nHadisler: fawazahmed0/hadith-api (Unlicense) – Türkçe tercüme.\nŞehir arama: Open-Meteo Geocoding (GeoNames, CC BY 4.0).\nKonumdan şehir: OpenStreetMap Nominatim (© OpenStreetMap katkıcıları, ODbL).\nEzan kaydı: Wikimedia Commons, \"Adhan.ogg\" (CC0).\nArapça yazı tipi: Amiri (SIL Open Font License).\nVakitler hesaplamaya dayanır; resmî takvimle birkaç dakika fark olabilir.'**
  String get aboutBody;

  /// No description provided for @permTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vakit bildirimleri'**
  String get permTitle;

  /// No description provided for @permBody.
  ///
  /// In tr, this message translates to:
  /// **'Namaz vakitlerinde hatırlatma yapabilmek için bildirim izni gerekir. Android\'de bildirimin tam vaktinde gelmesi için \"Alarmlar ve hatırlatıcılar\" izni de istenir. Bu izinleri istediğiniz zaman Ayarlar\'dan değiştirebilirsiniz.'**
  String get permBody;

  /// No description provided for @permAllow.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get permAllow;

  /// No description provided for @permLater.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get permLater;

  /// No description provided for @librarySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Güvenilir ve resmî kaynaklara bağlantılar'**
  String get librarySubtitle;

  /// No description provided for @reviewBook.
  ///
  /// In tr, this message translates to:
  /// **'Kitabı İncele'**
  String get reviewBook;

  /// No description provided for @favorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerim'**
  String get favorites;

  /// No description provided for @noFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Henüz favori eklemediniz.'**
  String get noFavorites;

  /// No description provided for @linkNote.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantılar tarayıcıda açılır; uygulama dosya indirmez.'**
  String get linkNote;

  /// No description provided for @openFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı açılamadı.'**
  String get openFailed;

  /// No description provided for @notifAtTitle.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} vakti'**
  String notifAtTitle(String prayer);

  /// No description provided for @notifAtBody.
  ///
  /// In tr, this message translates to:
  /// **'{city} için {prayer} vakti girdi.'**
  String notifAtBody(String city, String prayer);

  /// No description provided for @notifPreTitle.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} vaktine {n} dakika kaldı'**
  String notifPreTitle(String prayer, int n);

  /// No description provided for @hijriMonths.
  ///
  /// In tr, this message translates to:
  /// **'Muharrem,Safer,Rebîülevvel,Rebîülâhir,Cemâziyelevvel,Cemâziyelâhir,Recep,Şaban,Ramazan,Şevval,Zilkade,Zilhicce'**
  String get hijriMonths;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @date.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get date;

  /// No description provided for @currentLocation.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut konum'**
  String get currentLocation;

  /// No description provided for @change.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get change;

  /// No description provided for @fullText.
  ///
  /// In tr, this message translates to:
  /// **'Tam metin'**
  String get fullText;

  /// No description provided for @encyclopedia.
  ///
  /// In tr, this message translates to:
  /// **'Ansiklopedi maddesi'**
  String get encyclopedia;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
