import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;
// ignore: implementation_imports
import 'package:mobile_scanner/src/mobile_scanner_platform_interface.dart';
import 'package:lab_app/main.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/servisler/urun_servisi.dart';

import 'qr_okutma_test.dart' show SahteKamera, bekle, kameraTesti;
import 'sahte_firebase.dart';

// QR okutmadan deneyin bitmesine kadar bütün akış: uygulamanın kendi ekranları,
// kendi örnek ürünleri, sahte kamera ve bellekteki veritabanı ile.
void main() {
  late SahteKamera kamera;
  late SahteFirestore depo;

  setUpAll(() => depo = sahteFirebaseKur());

  Belge urunBelgesi(String kod) => depo.tablo('urunler').values.firstWhere((b) => b['qrKod'] == kod);
  Belge deneyBelgesi() => depo.tablo('deneyler').values.single;

  // Uygulamayı 6 örnek ürünle, ana sayfadan açar
  Future<void> uygulamayiAc(WidgetTester t, {String rol = 'Yönetici'}) async {
    MobileScannerPlatform.instance = kamera = SahteKamera();
    depo.temizle();
    await UrunServisi().ornekUrunleriEkle();
    // Test yıllar sonra da geçsin: geçmemiş tarihler ileri alınır
    for (final b in depo.tablo('urunler').values) {
      if (!const ['LBY-00421', 'LBY-00422'].contains(b['qrKod'])) {
        b['skt'] = Timestamp.fromDate(DateTime.now().add(const Duration(days: 400)));
      }
    }
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(
      locale: Locale('tr'),
      supportedLocales: [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AnaIskelet(),
    ));
    await bekle(t);
    lab.kisi = {'ad': 'Elif', 'soyad': 'Yılmaz', 'rol': rol, 'no': '10427'};
    lab.degisti();
    await bekle(t);
  }

  Future<void> dokun(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await bekle(t);
  }

  Future<void> okut(WidgetTester t, String kod) async {
    kamera.goster([kod]);
    await bekle(t);
  }

  Future<void> deneyEkleAc(WidgetTester t) => dokun(t, find.byTooltip('Deney ekle').first);

  Future<void> adVer(WidgetTester t, String ad, String buton) async {
    await dokun(t, find.text('Ürün seçimini tamamla'));
    await t.enterText(find.widgetWithText(TextField, 'Örn. Asit–Baz Titrasyonu'), ad);
    await bekle(t);
    await dokun(t, find.text(buton));
  }

  // 60 saniyelik onay sayacı test bitmeden dolsun
  Future<void> sayaciBitir(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 61));
  }

  kameraTesti('6 örnek ürünün etiketi ve boş etiket doğru tepkiyi verir', (t) async {
    await uygulamayiAc(t);
    await deneyEkleAc(t);

    await okut(t, 'LBY-00421');
    expect(find.textContaining('Hidrojen Peroksit %30 kullanılamaz: son kullanma tarihi 18 Kasım 2026'), findsOneWidget);
    await okut(t, 'LBY-00422');
    expect(find.textContaining('Sodyum Hipoklorit kullanılamaz: son kullanma tarihi 27 Kasım 2026'), findsOneWidget);
    expect(find.text('0 ürün'), findsOneWidget);
    await okut(t, 'LBY-00423');
    expect(find.text('1 ürün'), findsOneWidget);
    await okut(t, 'LBY-00424');
    expect(find.textContaining("Bakır(II) Sülfat Depo Dolap'ta"), findsOneWidget);
    await okut(t, 'LBY-00425');
    expect(find.text('2 ürün'), findsOneWidget);
    await okut(t, 'LBY-00426');
    expect(find.textContaining("Sodyum Hidroksit Depo Dolap'ta"), findsOneWidget);
    await okut(t, 'LBY-00500');
    expect(find.text('LBY-00500 henüz bir ürüne bağlı değil.'), findsOneWidget);

    expect(find.text('2 ürün'), findsOneWidget);
    expect(find.text('LBY-00423 · 500 mL'), findsOneWidget);
    expect(find.text('LBY-00425 · 120 mL'), findsOneWidget);
    expect(lab.loglar.where((l) => l.metin.startsWith('Engellendi')), hasLength(4));
  });

  kameraTesti('listeden çıkarılan ürün yeniden okutulup eklenebilir', (t) async {
    await uygulamayiAc(t);
    await deneyEkleAc(t);
    await okut(t, 'LBY-00423');
    await okut(t, 'LBY-00425');
    await dokun(t, find.byTooltip('Listeden çıkar').first);
    expect(find.text('1 ürün'), findsOneWidget);
    expect(find.text('Asetik Asit'), findsNothing);
    await okut(t, 'LBY-00423');
    expect(find.text('2 ürün'), findsOneWidget);
    await okut(t, 'LBY-00425');
    expect(find.text('Etanol zaten listede.'), findsOneWidget);
    expect(find.text('2 ürün'), findsOneWidget);
  });

  kameraTesti('Aktar ürünü veritabanında aktif dolaba alır, sonra okutunca eklenir', (t) async {
    await uygulamayiAc(t);
    await deneyEkleAc(t);
    await okut(t, 'LBY-00424');
    await dokun(t, find.text('Aktar'));
    expect(urunBelgesi('LBY-00424')['konum'], 'Aktif Dolap');
    expect(urunBelgesi('LBY-00424')['onayGerekli'], false);
    await okut(t, 'LBY-00423');
    await okut(t, 'LBY-00424');
    expect(find.text('2 ürün'), findsOneWidget);
  });

  kameraTesti('tehlikeli deney onaya gider, onaylanınca okutulan ürünlerle başlar', (t) async {
    await uygulamayiAc(t);
    await deneyEkleAc(t);
    await okut(t, 'LBY-00423');
    await okut(t, 'LBY-00425');
    await adVer(t, 'Esterleşme', 'Onaya gönder');
    expect(find.text('Yönetici Onayı'), findsOneWidget);
    expect(find.text('2 malzeme'), findsOneWidget);
    expect(deneyBelgesi()['durum'], 'onayBekliyor');

    await dokun(t, find.text('Onayla'));
    expect(deneyBelgesi()['durum'], 'aktif');
    expect([for (final m in deneyBelgesi()['malzemeler']) m['qrKod']], ['LBY-00423', 'LBY-00425']);
    expect(lab.aktifler.single.ad, 'Esterleşme');
    await sayaciBitir(t);
  });

  kameraTesti('reddedilen deney silinir', (t) async {
    await uygulamayiAc(t);
    await deneyEkleAc(t);
    await okut(t, 'LBY-00423');
    await adVer(t, 'Deneme', 'Onaya gönder');
    await dokun(t, find.text('Reddet'));
    expect(depo.tablo('deneyler'), isEmpty);
    await sayaciBitir(t);
  });

  kameraTesti('öğretmen kendi deneyini onaylayamaz, depodaki ürün için aktarım ister', (t) async {
    await uygulamayiAc(t, rol: 'Öğretmen');
    await deneyEkleAc(t);
    await okut(t, 'LBY-00424');
    await dokun(t, find.text('Aktarım iste'));
    expect(urunBelgesi('LBY-00424')['konum'], 'Depo Dolap');
    await okut(t, 'LBY-00423');
    await adVer(t, 'Deneme', 'Onaya gönder');
    expect(find.text('Onayla'), findsNothing);
    expect(find.text('Talebi geri çek'), findsOneWidget);
    await sayaciBitir(t);
  });

  kameraTesti('boş etiket: ürün kodla kaydedilir, sonra o etiketle bulunur ve ikinci kez bağlanmaz', (t) async {
    await uygulamayiAc(t);
    await dokun(t, find.byTooltip('Araçlarım').first);
    await dokun(t, find.text('Ürün Ekle'));
    await dokun(t, find.text('QR'));
    await okut(t, 'LBY-00500');
    expect(find.text('LBY-00500'), findsOneWidget); // formda "Bağlı şişe kodu"

    await t.enterText(find.widgetWithText(TextFormField, 'Örn. Hidrojen Peroksit'), 'Test Tuzu');
    await dokun(t, find.byType(DropdownButtonFormField<String>).at(0));
    await dokun(t, find.text('Tehlikesiz').last);
    await dokun(t, find.widgetWithText(TextFormField, 'gg.aa.yyyy'));
    await dokun(t, find.text('Tamam'));
    await t.enterText(find.widgetWithText(TextFormField, '0'), '250');
    await dokun(t, find.byType(DropdownButtonFormField<String>).at(1));
    await dokun(t, find.text('Aktif Dolap').last);
    await dokun(t, find.text('Ürünü kaydet'));

    final kayit = urunBelgesi('LBY-00500');
    expect((kayit['ad'], kayit['miktar'], kayit['konum'], kayit['tehlike']),
        ('Test Tuzu', 250.0, 'Aktif Dolap', 'Tehlikesiz'));

    // Aynı etiket artık boş sayılmaz, ürünün bilgilerini açar
    await dokun(t, find.text('Ürün Ekle'));
    await dokun(t, find.text('QR'));
    await okut(t, 'LBY-00500');
    expect(find.textContaining('Bu etiket zaten bu ürüne bağlı'), findsOneWidget);
    expect(find.text('Test Tuzu'), findsOneWidget);
    expect(depo.tablo('urunler'), hasLength(7));
    await dokun(t, find.byTooltip('Kapat'));
    await dokun(t, find.byTooltip('Geri'));
    await dokun(t, find.byType(BackButton));

    // Tehlikesiz ürünle deney onaysız başlar
    await deneyEkleAc(t);
    await okut(t, 'LBY-00500');
    await adVer(t, 'Onaysız Deney', 'Deneyi başlat');
    expect(find.text('Deney Bilgileri'), findsOneWidget);
    expect(deneyBelgesi()['durum'], 'aktif');
  });

  kameraTesti('birlikte tehlikeli eşleşen iki ürün onaya gider', (t) async {
    await uygulamayiAc(t);
    final asit = urunBelgesi('LBY-00423'), etanol = urunBelgesi('LBY-00425');
    asit['tehlike'] = etanol['tehlike'] = 'Tehlikesiz';
    final asitId = depo.tablo('urunler').entries.firstWhere((e) => e.value == asit).key;
    etanol['tehlikeliEslesmeler'] = [asitId];
    depo.yenile('urunler');
    await deneyEkleAc(t);
    await okut(t, 'LBY-00423');
    await okut(t, 'LBY-00425');
    await dokun(t, find.text('Ürün seçimini tamamla'));
    expect(find.text('Onaya gönder'), findsOneWidget);
  });

  // Onaysız deney başlatıp Deney Bilgileri'nde bırakır
  Future<void> onaysizDeney(WidgetTester t) async {
    await uygulamayiAc(t);
    urunBelgesi('LBY-00423')['tehlike'] = 'Tehlikesiz';
    depo.yenile('urunler');
    await deneyEkleAc(t);
    await okut(t, 'LBY-00423');
    await adVer(t, 'Titrasyon', 'Deneyi başlat');
  }

  kameraTesti('biten deneyde kullanılan miktar stoktan düşer, stoktan fazlası engellenir', (t) async {
    await onaysizDeney(t);
    Finder miktar() => find.descendant(of: find.byType(Row), matching: find.widgetWithText(TextField, '0')).first;
    await t.enterText(miktar(), '600');
    await bekle(t);
    expect(find.text('Stokta 500 mL'), findsOneWidget);
    await dokun(t, find.text('Deneyi bitir'));
    expect(find.textContaining('stokta yalnızca 500 mL var'), findsOneWidget);

    await t.enterText(find.widgetWithText(TextField, '600'), '25');
    await dokun(t, find.text('Başarılı'));
    lab.aktifler.single.sinif = '10. sınıf';
    await dokun(t, find.text('Deneyi bitir'));
    await dokun(t, find.text('Bitir'));
    expect(urunBelgesi('LBY-00423')['miktar'], 475);
    expect(deneyBelgesi()['durum'], 'tamamlandi');
  });

  kameraTesti('Malzeme Ekle ile okutulan ürün veritabanındaki deneye de eklenir', (t) async {
    await onaysizDeney(t);
    await dokun(t, find.text('Malzeme ekle'));
    await okut(t, 'LBY-00425');
    expect(find.text('Etanol'), findsOneWidget);
    expect(find.text('2 malzeme'), findsOneWidget);
    expect([for (final m in deneyBelgesi()['malzemeler']) m['ad']], ['Asetik Asit', 'Etanol']);
  });
}
