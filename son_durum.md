# Laby: Son Durum

**Tarih:** 17 Aralık 2026 · **Dal:** `emin` (`11cf2ad`)

Bu dosya yalnızca Flutter arayüzünün durumunu anlatır. Firebase ve güvenlik işleri kapsam dışıdır.

## Özet

Toplam 18 sayfanın 7'sinin arayüzü hazır, 11'i henüz yapılmadı.

| # | Sayfa | Figma tasarımı | Durum |
|---|---|---|---|
| 1 | Giriş | Yok | ✅ Hazır |
| 2 | İlk Kurulum / Şifre Oluştur | Var | ✅ Hazır |
| 3 | Ürün Ekle | Var | ✅ Hazır |
| 4 | Araçlarım | Var | ✅ Hazır |
| 5 | Envanter | Var | ✅ Hazır |
| 6 | Ana Sayfa | Var | ✅ Hazır, deneyler sahte veri |
| 7 | Deney Ekle | Var | ❌ Yapılmadı |
| 8 | Yönetici Onayı | Var | ❌ Yapılmadı |
| 9 | Deney Bilgileri | Var | ❌ Yapılmadı |
| 10 | Malzeme Ekle | Var | ❌ Yapılmadı |
| 11 | Deneyler | Var | ❌ Yapılmadı |
| 12 | Kullanıcılar | Var | ❌ Yapılmadı |
| 13 | Kullanıcı Ekle | Var | ❌ Yapılmadı |
| 14 | QR / NFC Okut | Var | ✅ Arayüz hazır, okuma sahte |
| 15 | Notlarım | Yok | ❌ Yapılmadı |
| 16 | QR Üret | Yok | ❌ Yapılmadı |
| 17 | Loglar | Yok | ❌ Yapılmadı |
| 18 | Takvim | Yok | ❌ Yapılmadı |

Figma tasarımı olmayan sayfalar uygulamanın genel temasına göre tasarlanır.

## Hazır sayfalar

| Sayfa | Dosya | Çalışanlar | Eksikler |
|---|---|---|---|
| **1. Giriş** | `giris.dart` | Numara ve şifreyle giriş, hata mesajları, şifreyi göster/gizle | Geçici giriş kısayolu kaldırılacak |
| **2. İlk Kurulum** | `ilk_kurulum.dart` | Geçici kodu doğrulama, şifre oluşturma | - |
| **3. Ürün Ekle** | `urun_ekle.dart` | Zorunlu alan kontrolü, tehlikeli birleşim seçimi, ürün kaydı | Okutulan etiket kodu kaydedilmiyor, çünkü okuma henüz sahte |
| **4. Araçlarım** | `araclarim.dart` | Altı araç kartı, rol rozeti, profil ve çıkış. Kullanıcı Ekle yalnızca yöneticiye görünür | Ürün Ekle dışındaki beş kartın sayfası yok |
| **5. Envanter** | `envanter.dart` | Firestore'dan canlı liste. Ad, formül, CAS ve QR ile arama. Konum, SKT, stok ve tehlike filtreleri. Ürün ayrıntısı | Depodaki ürün için yöneticiden aktarım isteme |
| **6. Ana Sayfa** | `ana_sayfa.dart` | Haftalık ve aylık takvim, SKT ve stok bildirimleri, yapılacak ekleme, işaretleme ve silme | Aktif deney ve son deneyler sahte. Yapılacaklar kaydedilmiyor. Deney butonlarının sayfası yok |
| **14. QR / NFC Okut** | `etiket_okut.dart` | QR ve NFC görünümleri arasında geçiş | Kamera ve NFC bağlı değil; dokununca örnek kod döner |

Dosyalar `lib/ekranlar/` klasöründedir. Yüzen alt menü `lib/main.dart` içindedir.

## Yapılmayan sayfalar

Uygulamada bu sayfalardan birine giden butonlar şimdilik "Bu sayfa hazırlanıyor" ekranını (`hazirlaniyor.dart`) açar. Yönetici Onayı, Malzeme Ekle ve Kullanıcı Ekle sayfalarına giden ayrı bir buton henüz yok.

| Sayfa | İçermesi gerekenler |
|---|---|
| **7. Deney Ekle** | NFC, QR veya isimle ürün ekleme, taranan ürün listesi, deney adı penceresi. SKT'si geçen veya depodaki ürünü engelleme |
| **8. Yönetici Onayı** | Öğretmen, deney ve tehlikeli malzeme bilgisi, 60 saniyelik geri sayım, Onayla ve Reddet |
| **9. Deney Bilgileri** | Malzeme miktarları, sonuç, sınıf, süre, puan, not ve Deneyi bitir |
| **10. Malzeme Ekle** | Devam eden deneye QR/NFC ile ürün ekleme |
| **11. Deneyler** | Hazır deneyler ve geçmiş deneylerim sekmeleri, arama, filtreler, stok rozeti |
| **12. Kullanıcılar** | Kullanıcı listesi, yetki düzenleme, şifre yenileme |
| **13. Kullanıcı Ekle** | Ad, soyad, rol ve ikincil onay yetkisi. Kayıttan sonra numara ve geçici kod |
| **15. Notlarım** | Kişisel notlar ve yapılacaklar |
| **16. QR Üret** | Boş şişe etiketlerini toplu üretme, PDF alma |
| **17. Loglar** | İşlem geçmişi, kullanıcı ve tarih filtresi |
| **18. Takvim** | Deneyleri ve planları gün gün gösterme. Ana sayfada yalnızca tarihleri gösteren aylık görünüm var |

## Teslimden önce kaldırılacak geçici kodlar

İlk ikisi yalnızca geliştirme (debug) modunda çalışır.

- **Boş alanlarla giriş:** `lib/ekranlar/giris.dart`, `_girisYap` içinde.
- **Örnek kullanıcı (Elif Yılmaz, Yönetici):** `lib/yardimcilar.dart` içindeki `ornekKullanici`. Ana Sayfa ve Araçlarım kullanıyor.
- **Örnek etiket kodu (`LBY-00427`):** `lib/ekranlar/etiket_okut.dart` içinde.
- **Sahte deney ve yapılacaklar:** `lib/ekranlar/ana_sayfa.dart` içinde.

## Test durumu

- 1–6. sayfalar ve QR/NFC Okut tarayıcıda 390 ve 320 px genişlikte denendi; bilinen açık arayüz hatası yok.
- `flutter analyze` hata vermiyor, yalnızca `material.dart` için kullanımdan kalkma bilgisi gösteriyor.
- **Denenmeyenler:** telefon ve emülatör, gerçek hesapla giriş, geçici kodla hesap açma, veritabanına ürün kaydetme.

## Önerilen sıra

1. Deney akışı: Deney Ekle, Yönetici Onayı, Deney Bilgileri, Malzeme Ekle (7–10)
2. Deneyler (11) ve Ana Sayfa'daki sahte deneylerin kaldırılması
3. Kullanıcılar ve Kullanıcı Ekle (12–13)
4. Notlarım, QR Üret, Loglar, Takvim (15–18)
