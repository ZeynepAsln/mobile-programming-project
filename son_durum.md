# Laby: Son Durum

**Tarih:** 19 Aralık 2026 · **Dal:** `emin`

Bu dosya yalnızca Flutter arayüzünün durumunu anlatır. Firebase ve güvenlik işleri kapsam dışıdır.

## Özet

18 sayfanın tamamının arayüzü hazır ve sayfalar birbirine bağlı. Şişe okutma sahte. Deney, kullanıcı, not, log ve planlar yalnızca bellekte tutuluyor; uygulama kapanınca veya yeniden giriş yapılınca başa dönüyor.

| # | Sayfa | Figma tasarımı | Dosya | Durum |
|---|---|---|---|---|
| 1 | Giriş | Yok | `giris.dart` | ✅ Hazır, geçici giriş kısayolu var |
| 2 | İlk Kurulum / Şifre Oluştur | Var | `ilk_kurulum.dart` | ✅ Hazır |
| 3 | Ürün Ekle | Var | `urun_ekle.dart` | ✅ Hazır, okutulan etiket kodu kaydedilmiyor |
| 4 | Araçlarım | Var | `araclarim.dart` | ✅ Hazır |
| 5 | Envanter | Var | `envanter.dart` | ✅ Hazır |
| 6 | Ana Sayfa | Var | `ana_sayfa.dart` | ✅ Hazır |
| 7 | Deney Ekle | Var | `deney_ekle.dart` | ✅ Hazır, okuma sahte |
| 8 | Yönetici Onayı | Var | `yonetici_onayi.dart` | ✅ Hazır |
| 9 | Deney Bilgileri | Var | `deney_bilgileri.dart` | ✅ Hazır |
| 10 | Malzeme Ekle | Var | `malzeme_ekle.dart` | ✅ Hazır, okuma sahte |
| 11 | Deneyler | Var | `deneyler.dart`, `deney_ayrinti.dart` | ✅ Hazır |
| 12 | Kullanıcılar | Var | `kullanicilar.dart` | ✅ Hazır |
| 13 | Kullanıcı Ekle | Var | `kullanici_ekle.dart` | ✅ Hazır |
| 14 | QR / NFC Okut | Var | `etiket_okut.dart` | ✅ Hazır, okuma sahte |
| 15 | Notlarım | Yok | `notlarim.dart` | ✅ Hazır |
| 16 | QR Üret | Yok | `qr_uret.dart` | ✅ Hazır |
| 17 | Loglar | Yok | `loglar.dart` | ✅ Hazır |
| 18 | Takvim | Yok | `takvim.dart` | ✅ Hazır |

Sayfalar `lib/ekranlar/` klasöründedir. Figma tasarımı olmayanlar genel temaya göre tasarlandı. Deney Ayrıntısı ekranı da tasarımda yoktu; Deneyler'deki kartlar açılabilsin diye eklendi.

## Uygulanan kurallar

Kurallar proje belgelerinden alındı ve `lib/servisler/lab_verisi.dart` içinde toplandı.

- SKT'si geçen, stoğu biten veya depodaki ürün deneye eklenemez.
- Depodaki ürünü yönetici aktif dolaba taşır; öğretmen aktarım ister.
- Tehlikeli ürün veya tehlikeli birleşim varsa deney yönetici onayına gider. 60 saniyede karar verilmezse onay ikincil yetkiliye aktarılır.
- Öğretmen kendi deneyini onaylayamaz.
- Deney bitince kullanılan miktar stoktan düşer. Stoktan fazla miktar girilemez.
- Yapılan işlemler Loglar sayfasına yazılır.
- Ürün Ekle, Kullanıcı Ekle, QR Üret ve Loglar yalnızca yöneticiye görünür.

## Klasörler

| Klasör | İçerik |
|---|---|
| `lib/ekranlar/` | Sayfalar |
| `lib/parcalar/` | Ortak parçalar: alt menü, başlık, kart, düğme, tarama alanı, yapılacaklar |
| `lib/modeller/` | Ürün, deney, kullanıcı, log, not ve plan sınıfları |
| `lib/servisler/` | Firebase servisleri ve ortak veri (`lab_verisi.dart`) |

Yeni paketler: `pdf`, `printing`, `barcode_widget`, `flutter_localizations`. Projeyi çektikten sonra `flutter pub get` çalıştırılmalı.

## Eksikler

- Kamera ve NFC bağlı değil; tarama alanına dokununca sıradaki uygun ürün eklenir.
- Deneyler, kullanıcılar, notlar, yapılacaklar, loglar ve planlar veritabanına kaydedilmiyor. Stok düşümü ve dolap değişikliği de Firestore'a yazılmıyor.
- Kullanıcı Ekle gerçek hesap açmıyor; gösterilen geçici kodla giriş yapılamaz.

## Ekipçe karar verilecek

- Devam eden deneye sonradan tehlikeli malzeme eklenince yeniden yönetici onayı istenmiyor. Belgelerde bununla ilgili kural yok.

## Teslimden önce kaldırılacak geçici kodlar

- **Boş alanlarla giriş:** `lib/ekranlar/giris.dart`, `_girisYap` içinde. Yalnızca geliştirme (debug) modunda çalışır.
- **Örnek kullanıcı (Elif Yılmaz, Yönetici):** `lib/yardimcilar.dart` içindeki `ornekKullanici`. Yalnızca geliştirme modunda kullanılır.
- **Örnek veriler:** `lib/servisler/lab_verisi.dart`, `_ornekVerileriKur` içinde. Yayın sürümünde de görünür.
- **Örnek etiket kodu (`LBY-00427`):** `lib/ekranlar/etiket_okut.dart` içinde.

## Test durumu

- Figma tasarımı olan sayfalar tasarımla iki kez karşılaştırıldı. Sayfalar 390 px genişlikte denendi, çoğuna 320 px'de de bakıldı.
- Sayfa geçişleri, takvim, düğmeler ve formlar tarayıcıda üç tur denendi; bilinen açık hata yok.
- `flutter analyze` hata vermiyor, yalnızca `material.dart` için kullanımdan kalkma bilgisi gösteriyor.
- **Denenmeyenler:** telefon ve emülatör, gerçek hesapla giriş, geçici kodla hesap açma, veritabanına ürün kaydetme, "PDF al" düğmesinin paylaşma penceresi (PDF'in kendisi üretiliyor).

## Bilinen sorun: Android derlemesi

`flutter build apk` şu an duruyor: `android/settings.gradle.kts` içindeki Android Gradle Plugin sürümü 9.1.0, Flutter en az 9.1.1 istiyor. Bu ayar değiştirilmedi.

Sürüm denetimi atlanınca (`flutter build apk --debug --android-skip-build-dependency-validation`) debug APK'sı derleniyor. Yani yeni paketler Android derlemesini bozmuyor; kalıcı çözüm sürümü 9.1.1'e yükseltmek.
