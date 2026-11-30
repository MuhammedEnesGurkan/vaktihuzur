// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Vakit-i Huzur';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navTimes => 'Namaz Vakitleri';

  @override
  String get navLibrary => 'Kütüphane';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get prayerImsak => 'İmsak';

  @override
  String get prayerGunes => 'Güneş';

  @override
  String get prayerOgle => 'Öğle';

  @override
  String get prayerIkindi => 'İkindi';

  @override
  String get prayerAksam => 'Akşam';

  @override
  String get prayerYatsi => 'Yatsı';

  @override
  String get nextPrayer => 'Sıradaki Namaz';

  @override
  String get timeLeft => 'Kalan Süre';

  @override
  String get verseOfDay => 'Günün Ayeti';

  @override
  String get hadithOfDay => 'Günün Hadisi';

  @override
  String verseRef(String surah, int ayah) {
    return '$surah Sûresi, $ayah. Âyet';
  }

  @override
  String translationBy(String name) {
    return 'Meal: $name (AlQuran Cloud)';
  }

  @override
  String get collectionBukhari => 'Sahîh-i Buhârî';

  @override
  String get collectionMuslim => 'Sahîh-i Müslim';

  @override
  String get collectionNawawi => 'Kırk Hadis (Nevevî)';

  @override
  String hadithNumber(int n) {
    return 'Hadis no: $n';
  }

  @override
  String get hadithDataset => 'Türkçe metin: hadith-api açık veri seti';

  @override
  String get gradeLabel => 'Sıhhat';

  @override
  String get sahihCollection => 'Sahih hadis külliyatı';

  @override
  String get previousDayNotice =>
      'Çevrimdışı: bugünün içeriği alınamadı, son kaydedilen gösteriliyor.';

  @override
  String offlineBanner(String date) {
    return 'Çevrimdışı – kayıtlı vakitler gösteriliyor. Son güncelleme: $date';
  }

  @override
  String get noData =>
      'Vakit verisi alınamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get noTodayData =>
      'Bugüne ait kayıtlı vakit yok. Güncel vakitler için internete bağlanın.';

  @override
  String get contentError => 'İçerik şu anda alınamadı.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get share => 'Paylaş';

  @override
  String get favorite => 'Favorilere ekle';

  @override
  String get unfavorite => 'Favorilerden çıkar';

  @override
  String get daily => 'Günlük Vakitler';

  @override
  String get monthly => 'Aylık Takvim';

  @override
  String get alarmSettings => 'Alarm Ayarları';

  @override
  String alarmFor(String prayer) {
    return '$prayer alarmı';
  }

  @override
  String get alarmEnabled => 'Vakitte bildirim';

  @override
  String get alarmSound => 'Uyarı türü';

  @override
  String get soundEzan => 'Ezan sesi';

  @override
  String get soundChime => 'Sesli uyarı';

  @override
  String get soundSystem => 'Bildirim sesi';

  @override
  String get soundVibrate => 'Titreşim';

  @override
  String get soundSilent => 'Sessiz bildirim';

  @override
  String get preAlert => 'Ön hatırlatma';

  @override
  String get preNone => 'Yok';

  @override
  String minutesBefore(int n) {
    return '$n dk önce';
  }

  @override
  String get iosSoundNote =>
      'iOS bildirim seslerini 30 saniyeyle sınırlar; ezan yerine kısa bir uyarı sesi çalar.';

  @override
  String get alarmTapHint => 'Ayrıntılı alarm ayarı için vakte dokunun.';

  @override
  String get citySelectTitle => 'Şehrinizi Seçin';

  @override
  String get citySelectSubtitle =>
      'Namaz vakitlerini görebilmek için bulunduğunuz şehri seçin.';

  @override
  String get useLocation => 'Konumumu Kullan';

  @override
  String get useLocationDesc =>
      'Bulunduğunuz şehri otomatik olarak belirleyelim.';

  @override
  String get allow => 'İzin Ver';

  @override
  String get searchCity => 'Şehir veya ilçe ara';

  @override
  String get popularCities => 'Popüler Şehirler';

  @override
  String get searchResults => 'Sonuçlar';

  @override
  String get noResults => 'Sonuç bulunamadı.';

  @override
  String get locationDenied =>
      'Konum izni verilmedi. Şehrinizi aramayla seçebilirsiniz.';

  @override
  String get locationOff =>
      'Konum servisleri kapalı. Açın ya da şehrinizi arayın.';

  @override
  String get searchError =>
      'Arama yapılamadı. İnternet bağlantınızı kontrol edin.';

  @override
  String get settingsCity => 'Şehir';

  @override
  String get settingsMethod => 'Hesaplama yöntemi';

  @override
  String methodAuto(String name) {
    return 'Otomatik – $name';
  }

  @override
  String get settingsSchool => 'İkindi hesabı';

  @override
  String get schoolStandard => 'Standart (Diyanet, Şâfiî)';

  @override
  String get schoolHanafi => 'Hanefî (asr-ı sânî)';

  @override
  String get settingsHighLat => 'Yüksek enlem kuralı';

  @override
  String get highLatAngle => 'Açı bazlı';

  @override
  String get highLatMidnight => 'Gece yarısı';

  @override
  String get highLatSeventh => 'Gecenin yedide biri';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsNotifications => 'Bildirim izinleri';

  @override
  String get notifAllowed => 'Bildirimler açık';

  @override
  String get notifDenied => 'Bildirimler kapalı';

  @override
  String get exactDenied =>
      'Tam zamanlı alarm izni yok; bildirimler birkaç dakika gecikebilir.';

  @override
  String get requestPermissions => 'İzinleri iste';

  @override
  String get settingsAbout => 'Kaynaklar ve lisanslar';

  @override
  String get aboutBody =>
      'Namaz vakitleri: AlAdhan API (Türkiye için Diyanet yöntemi).\nKur\'an ve meal: AlQuran Cloud API – Diyanet İşleri meali.\nHadisler: fawazahmed0/hadith-api (Unlicense) – Türkçe tercüme.\nŞehir arama: Open-Meteo Geocoding (GeoNames, CC BY 4.0).\nKonumdan şehir: OpenStreetMap Nominatim (© OpenStreetMap katkıcıları, ODbL).\nEzan kaydı: Wikimedia Commons, \"Adhan.ogg\" (CC0).\nArapça yazı tipi: Amiri (SIL Open Font License).\nVakitler hesaplamaya dayanır; resmî takvimle birkaç dakika fark olabilir.';

  @override
  String get permTitle => 'Vakit bildirimleri';

  @override
  String get permBody =>
      'Namaz vakitlerinde hatırlatma yapabilmek için bildirim izni gerekir. Android\'de bildirimin tam vaktinde gelmesi için \"Alarmlar ve hatırlatıcılar\" izni de istenir. Bu izinleri istediğiniz zaman Ayarlar\'dan değiştirebilirsiniz.';

  @override
  String get permAllow => 'Devam';

  @override
  String get permLater => 'Şimdi değil';

  @override
  String get librarySubtitle => 'Güvenilir ve resmî kaynaklara bağlantılar';

  @override
  String get reviewBook => 'Kitabı İncele';

  @override
  String get favorites => 'Favorilerim';

  @override
  String get noFavorites => 'Henüz favori eklemediniz.';

  @override
  String get linkNote =>
      'Bağlantılar tarayıcıda açılır; uygulama dosya indirmez.';

  @override
  String get openFailed => 'Bağlantı açılamadı.';

  @override
  String notifAtTitle(String prayer) {
    return '$prayer vakti';
  }

  @override
  String notifAtBody(String city, String prayer) {
    return '$city için $prayer vakti girdi.';
  }

  @override
  String notifPreTitle(String prayer, int n) {
    return '$prayer vaktine $n dakika kaldı';
  }

  @override
  String get hijriMonths =>
      'Muharrem,Safer,Rebîülevvel,Rebîülâhir,Cemâziyelevvel,Cemâziyelâhir,Recep,Şaban,Ramazan,Şevval,Zilkade,Zilhicce';

  @override
  String get today => 'Bugün';

  @override
  String get date => 'Tarih';

  @override
  String get currentLocation => 'Mevcut konum';

  @override
  String get change => 'Değiştir';

  @override
  String get fullText => 'Tam metin';

  @override
  String get encyclopedia => 'Ansiklopedi maddesi';
}
