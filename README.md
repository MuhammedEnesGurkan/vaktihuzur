# Vakit-i Huzur

Namaz vakitleri, ezan alarmı, günün ayeti ve hadisi sunan; reklamsız, hesap gerektirmeyen,
sunucusuz bir Flutter uygulaması (Android + iOS). Varsayılan dil Türkçe, İngilizce hazır.

## Özellikler

- **Şehir seçimi:** Dünya genelinde şehir/ilçe arama (aynı isimli şehirler bölge ve ülke ile ayrılır),
  isteğe bağlı GPS, çevrimdışı popüler şehirler. Seçim cihazda saklanır, Ayarlar'dan değiştirilir.
- **Ana sayfa:** Şehir, miladi ve hicri tarih, sıradaki namaz, canlı geri sayım, 6 vakit (alarm durumu ikonlu),
  Günün Ayeti (Arapça + Diyanet meali), Günün Hadisi (Türkçe + Arapça, kaynak ve numara).
- **Namaz Vakitleri:** Günlük liste (vakit başına alarm anahtarı) ve 30 günlük aylık takvim.
- **Hesaplama:** Türkiye için Diyanet (AlAdhan yöntem 13), diğer ülkeler için ülkeye uygun yöntem
  (Ümmü'l-Kurâ, ISNA, MWL…), elle değiştirilebilir. İkindi (Standart/Hanefî) ve yüksek enlem kuralı seçilebilir.
  Saatler API'den şehrin kendi UTC farkıyla gelir; yaz/kış saati geçişleri otomatik (test edildi: Londra 29 Mart).
- **Alarmlar:** Her vakit için ayrı: ezan sesi, sesli uyarı (zil), bildirim sesi, titreşim, sessiz;
  ayrıca 5/10/15/30 dk ön hatırlatma. İnternet gerekmez; telefon yeniden başlayınca alarmlar geri yüklenir.
- **Kütüphane:** 8 eser için yalnızca resmî/yasal kaynak bağlantıları (tarayıcıda açılır, dosya indirilmez/gömülmez).
- **Favoriler ve paylaşım:** Ayet ve hadisler favorilere eklenir, paylaşılır.
- **Çevrimdışı:** 30+ günlük vakit önbelleği; son ayet/hadis saklanır. Eski veri "güncel" gibi gösterilmez
  (bugüne ait kayıt yoksa uyarı, önceki günün ayet/hadisi açıkça etiketlenir). İnternet gelince
  (uygulamaya dönüşte ve çevrimdışıyken 2 dakikada bir) otomatik güncellenir.
- Açık/koyu tema, Material 3, Amiri Arapça yazı tipi (gömülü, çevrimdışı çalışır).

## Kurulum ve derleme

Gereksinimler: Flutter 3.50+ (Dart 3.14), Android SDK (compileSdk 37), iOS için Xcode (macOS).

```powershell
flutter pub get
flutter run                      # bağlı cihaz/emülatör
flutter build apk --release      # Android APK
flutter build appbundle          # Play Store
flutter build ipa                # iOS (macOS + imzalama gerekir)
```

Testler:

```powershell
flutter test                                            # birim + widget testleri (18)
adb shell pm clear com.vakithuzur.app; flutter test integration_test -d <cihaz>   # canlı API ile uçtan uca
```

Varlıkları yeniden üretmek (ikon, açılış logosu, zil sesi — `tool/make_assets.py`, Pillow gerekir):

```powershell
python tool/make_assets.py
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

İmzalama: Release APK, `android/key.properties` (gitignore'da) varsa o anahtarla imzalanır; yoksa debug
anahtarına düşer. CI anahtarı `ANDROID_KEYSTORE_BASE64` ve `ANDROID_KEY_PASSWORD` secret'larından alır.
Anahtarı kaybetmek, kullanıcıların güncelleme alamaması demektir — yedeğini saklayın.

Windows notu: Pub önbelleği (C:) ile proje farklı sürücüdeyse Kotlin artımlı derleme bozulur;
`android/gradle.properties` içinde `kotlin.incremental=false` bu yüzden açık.

## Mimari

```
lib/
  main.dart, app.dart          açılış, splash, alt menü, alarm yeniden planlama tetikleri
  core/                        tema, desenler/cami çizimi, biçimlendirme, Hive tabanlı JSON deposu
  data/                        modeller + her API için ayrı servis (prayer_api, content_api, geo_api)
  state/providers.dart         Riverpod: şehir, ayarlar, alarmlar, vakit önbelleği, günlük içerik, favoriler
  notifications/               flutter_local_notifications ile planlama (saf event hesaplama + platform katmanı)
  features/                    ekranlar: şehir, ana sayfa, vakitler, alarm sayfası, kütüphane, ayarlar
  l10n/                        app_tr.arb (şablon), app_en.arb — yeni dil = yeni .arb dosyası
```

API sağlayıcısı değişirse yalnızca ilgili `data/*_api.dart` değişir. Her ağ hatası önbelleğe düşer, uygulama çökmez.

## Kullanılan ücretsiz servisler

| Özellik | Servis | Koşullar / limit | Uygulamanın kullanımı |
|---|---|---|---|
| Namaz vakitleri | [AlAdhan](https://aladhan.com/prayer-times-api) `/v1/calendar` | Ücretsiz, anahtar yok | Şehir/ayar değişince ve ayda ~1 kez, 2–3 istek |
| Ayet + meal | [AlQuran Cloud](https://alquran.cloud/api) (`quran-uthmani`, `tr.diyanet`) | Ücretsiz, anahtar yok | Günde 1 istek |
| Hadis (Türkçe) | [fawazahmed0/hadith-api](https://github.com/fawazahmed0/hadith-api) – jsDelivr CDN | Unlicense (kamu malı), ücretsiz CDN | Günde ~2 istek |
| Şehir arama | [Open-Meteo Geocoding](https://open-meteo.com/en/docs/geocoding-api) (GeoNames) | Ticari olmayan kullanım ücretsiz, <10.000 istek/gün, CC BY 4.0 atıf | Yalnızca arama yazılırken (450 ms bekleme) |
| GPS → şehir adı | [OSM Nominatim](https://nominatim.org/release-docs/latest/api/Reverse/) | En fazla 1 istek/sn, User-Agent zorunlu, ODbL atıf | Yalnızca "Konumumu Kullan" düğmesinde |

Değerlendirilip kullanılmayanlar:
- **UmmahAPI** — çalışıyor, ancak hadislerde Türkçe metin yok (Arapça/İngilizce).
- **Diyanet Awqat Salah** — kullanıcı hesabı ve token (Auth/Login) gerektiriyor, anahtarsız uç nokta 401 döner.
  Servis katmanı hazır olduğundan ileride `PrayerApi` yerine eklenebilir.

> Ticari yayın planlanırsa Open-Meteo'nun ücretli planı ya da kendi GeoNames veritabanı gerekir.

## Alarm davranışı (platform farkları)

**Android:** Her ses türü için ayrı bildirim kanalı (Android sesi kanal başına sabitler). Tam zamanlı
alarm için `SCHEDULE_EXACT_ALARM` istenir; verilmezse alarmlar `inexact` modda birkaç dakika gecikebilir
(Ayarlar ekranında gösterilir). Yeniden başlatma/güncelleme sonrası eklentinin `ScheduledNotificationBootReceiver`'ı
alarmları geri yükler. Alarmlar mutlak UTC anına kurulduğu için cihaz saat dilimi değişse de kaymaz.
Şehir/ayar/alarm değişince ve uygulama her açıldığında yeniden planlanır (en fazla 300 bildirim).
Bazı üreticilerin pil optimizasyonu bildirimleri geciktirebilir.

**iOS:** Bekleyen yerel bildirim sınırı 64 olduğundan en yakın 60 bildirim kurulur (~10 gün);
uygulama açıldıkça yenilenir. iOS bildirim sesleri 30 sn ile sınırlı olduğundan "ezan" seçeneği
kısa zil sesini (`chime.wav`) çalar; titreşim/sessiz seçenekleri sessiz bildirim olarak gelir.

## Lisanslar ve kaynaklar

- Ezan kaydı: Wikimedia Commons, [`Adhan.ogg`](https://commons.wikimedia.org/wiki/File:Adhan.ogg) — **CC0** (Android `res/raw/ezan.ogg`).
- Zil sesi, uygulama ikonu, açılış logosu ve kitap kapakları bu projede üretilmiştir (`tool/make_assets.py`, uygulama içi çizim).
- Amiri yazı tipi — SIL Open Font License (`assets/fonts/OFL.txt`).
- Kütüphane bağlantıları: Diyanet Kur'an Platformu, Hadislerle İslam (Diyanet), Sunnah.com, TDV İslâm Ansiklopedisi.
  Telifli PDF bağlantısı yoktur.

## Doğrulananlar ve sınırlar

Doğrulandı (Pixel emülatörü, Android 16): ilk açılış → şehir seçimi, dünya şehri arama, canlı vakitler,
hicri tarih, geri sayım, ayet/hadis, izin akışı, tam zamanlı alarmların sistemde kurulduğu (`dumpsys alarm`),
bildirim kanallarının doğru seslerle oluştuğu (`dumpsys notification`), açık/koyu tema; 18 birim/widget testi
ve 1 entegrasyon testi geçiyor. İstanbul için hesaplanan vakitler Diyanet takvimiyle ±1 dk uyumlu.

Doğrulanmadı / bilinen sınırlar:
- **iOS** derlenmedi ve test edilmedi (bu makinede macOS/Xcode yok). Yapılandırma (izin metinleri, bildirim
  delegesi, `chime.wav` paketlemesi, paket kimliği) hazırlandı.
- Bildirimin vakit geldiğinde **gerçekten çaldığı** emülatörde beklenip dinlenmedi; planlama ve kanallar doğrulandı.
- AlAdhan'ın Diyanet yöntemi "experimental" etiketli; resmî takvimle zaman zaman 1–2 dk fark olabilir.
- Ezan kaydının (CC0, ~34 sn) ses kalitesi dinlenerek değerlendirilmedi; dosya `res/raw/ezan.ogg` değiştirilerek güncellenebilir.
- Ülke → şehir listesiyle gezinme yerine arama kullanılır (dünya şehir veritabanı uygulamaya gömülmedi).
