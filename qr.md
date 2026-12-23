# QR Testi

**Tarih:** 23 Aralık 2026

Etiketler: [labby_qr_etiketleri.pdf](./qr_test/labby_qr_etiketleri.pdf) (2 sayfa, 7 QR). Yazdır ya da bilgisayar ekranından okut.

## Denemeden önce

- Yönetici hesabıyla gir, kamera izninde **"Uygulamayı kullanırken"** seçeneğini seç.
- Kameraya tek seferde bir QR göster.
- Aynı QR'ı yeniden okutmak için kamerayı 2 saniye QR'dan uzaklaştır.
- **Denemeler ortak veritabanını değiştirir:** "Aktar", ürün kaydetme, deney oluşturma ve bitirme kalıcıdır.

## 1. QR'ları okut

| ✓ | QR | Nerede | Ne olmalı |
|---|---|---|---|
| ☐ | `LBY-00423` Asetik Asit | Deney Ekle | Listeye eklenir |
| ☐ | `LBY-00425` Etanol | Deney Ekle | Listeye eklenir |
| ☐ | `LBY-00421` Hidrojen Peroksit | Deney Ekle | Engellenir, tarihi 18 Kasım 2026'da geçti |
| ☐ | `LBY-00422` Sodyum Hipoklorit | Deney Ekle | Engellenir, tarihi 27 Kasım 2026'da geçti |
| ☐ | `LBY-00424` Bakır(II) Sülfat | Deney Ekle | Depoda olduğu için engellenir, "Aktar" çıkar |
| ☐ | `LBY-00426` Sodyum Hidroksit | Deney Ekle | Depoda olduğu için engellenir, "Aktar" çıkar |
| ☐ | `LBY-00500` Boş etiket | Araçlarım → Ürün Ekle → QR | Kod "Bağlı şişe kodu" satırına gelir |

Bu sonuçlar örnek ürünlerin ilk hâline göredir. Ürünün tarihi veya dolabı değiştiyse sonuç da değişir.

## 2. Akışları dene

- ☐ **Onay:** Asetik Asit ve Etanol ile deney oluştur. Tehlikeli oldukları için yönetici onayına gitmeli.
- ☐ **Boş etiket:** `LBY-00500` ile "Test" adında, Tehlikesiz ve Aktif Dolap'ta bir ürün kaydet. Aynı etiketi yine Ürün Ekle → QR'dan okutunca ürünün bilgileri açılmalı.
- ☐ **Onaysız deney:** Yalnızca "Test" ürünüyle deney oluştur. Onay istemeden başlamalı.
- ☐ **Stok:** Bir deneyi miktar girip bitir. Envanter'de stok o kadar düşmeli.

## Bilinen hata

**Malzeme Ekle'den eklenen ürün veritabanına yazılmıyor.** Devam eden deneye okutulan ürün ekranda görünüyor ama kaydedilmiyor. Koda göre, deney bitirilmeden uygulama kapanırsa veya deney listesi yenilenirse ürün kaybolur. Henüz düzeltilmedi.

## Şimdiye kadar denenenler

| Ne | Durum |
|---|---|
| Asetik Asit'i gerçek telefonda okutma | ✅ Listeye eklendi |
| `00423`, `00424` ve `00500`'ü Android emülatöründe canlı kamerayla okutma | ✅ Doğru tepki verdi |
| 7 QR görselinin ve PDF'in okunması (bilgisayarda) | ✅ Hepsi doğru kodu veriyor |
| 7 kodun uygulamadaki tepkisi (otomatik test) | ✅ Geçti |
| Listeden çıkarma, "Aktar", onay, ret, öğretmen yetkisi (otomatik test) | ✅ Geçti |
| Boş etiketi ürüne bağlama, tehlikeli eşleşme (otomatik test) | ✅ Geçti |
| Malzeme Ekle'nin veritabanına kaydı (otomatik test) | ❌ Hata var, yukarıda |
| Deney bitince stoktan düşme (otomatik test) | ❔ Test yarıda kesildi, nedeni incelenmedi |
| Diğer 6 QR gerçek telefonda | ☐ Sonucu henüz yazılmadı |

Akış testleri 1 tur, sahte kamera ve bellekteki sahte veritabanıyla çalıştırıldı, sonra projeden kaldırıldı. Gerçek veritabanıyla denenmedi.

## Hata bulursan

Hangi QR'da ve hangi ekranda olduğunu, çıkan mesajı ve varsa ekran görüntüsünü yaz.
