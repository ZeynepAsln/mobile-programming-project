import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/servisler/urun_servisi.dart';
import 'package:lab_app/servisler/deney_servisi.dart';

// Bütün ekranların ortak verisi. Ekranlar ListenableBuilder(listenable: lab) ile dinler.
//
// Ürünler, deneyler ve giriş yapan kişi Firestore'dan okunur. Kullanıcılar, loglar, notlar
// ve planlar şimdilik telefonun belleğindeki örnek veridir; uygulama kapanınca sıfırlanır.
final lab = LabVerisi();

class LabVerisi extends ChangeNotifier {
  static const onaySuresi = Duration(seconds: 60);

  late final _urunServisi = UrunServisi();
  late final _deneyServisi = DeneyServisi();
  StreamSubscription<List<Urun>>? _urunDinleyici;
  StreamSubscription<List<Deney>>? _deneyDinleyici;
  late final _kullaniciServisi = KullaniciServisi();
  StreamSubscription<List<Kullanici>>? _kullaniciDinleyici;

  // ---- Giriş yapan kişi ----
  Map<String, dynamic>? kisi;
  bool kisiYukleniyor = true;
  String get ad => '${kisi?['ad'] ?? ''}';
  String get tamAd => '$ad ${kisi?['soyad'] ?? ''}'.trim();
  String get rol => '${kisi?['rol'] ?? ''}';
  bool get yonetici => rol == 'Yönetici';

  // ---- Ürünler ----
  List<Urun>? _hamUrunler; // Firestore'dan gelen hâli (null = henüz yüklenmedi)
  Object? urunHatasi;
  final Map<String, double> _kullanilan = {}; // biten deneylerde harcanan miktar
  final Set<String> _aktifeTasinan = {}; // yöneticinin aktif dolaba aldığı ürünler
  final Set<String> aktarimIstenen = {}; // öğretmenin aktif dolaba istediği ürünler

  bool get urunlerHazir => _hamUrunler != null;

  List<Urun> get urunler => [
        for (final u in _hamUrunler ?? const <Urun>[])
          u.degistir(
            miktar: max(0, u.miktar - (_kullanilan[u.id] ?? 0)),
            konum: _aktifeTasinan.contains(u.id) ? 'Aktif Dolap' : null,
            onayGerekli: _aktifeTasinan.contains(u.id) ? false : null,
          ),
      ];

  // ---- Örnek veriler ----
  List<Deney> deneyler = [];
  List<HazirDeney> hazirDeneyler = [];
  List<Kullanici> kullanicilar = [];
  List<LogKaydi> loglar = []; // en yeni başta
  List<Not> notlar = [];
  List<Yapilacak> yapilacaklar = [];
  List<Plan> planlar = [];
  List<String> bosEtiketler = []; // QR Üret ile oluşturulan, henüz ürüne bağlanmamış kodlar

  List<Deney> get bekleyenler => deneyler.where((d) => d.durum == DeneyDurumu.onayBekliyor).toList();
  List<Deney> get aktifler => deneyler.where((d) => d.durum == DeneyDurumu.aktif).toList();
  List<Deney> get gecmis => deneyler.where((d) => d.durum == DeneyDurumu.tamamlandi).toList()
    ..sort((a, b) => b.baslangic.compareTo(a.baslangic));

  // Ana iskelet açılınca bir kez çağrılır (her girişte temiz başlar)
  void baslat() {
    _ornekVerileriKur();
    _kullanilan.clear();
    _aktifeTasinan.clear();
    aktarimIstenen.clear();
    bosEtiketler = [];
    _hamUrunler = null;
    urunHatasi = null;
    kisi = null;
    kisiYukleniyor = true;

    _urunDinleyici?.cancel();
    _urunDinleyici = _urunServisi.urunleriDinle().listen(
      (u) {
        _hamUrunler = u;
        urunHatasi = null;
        notifyListeners();
      },
      onError: (Object hata) {
        urunHatasi = hata;
        notifyListeners();
      },
    );

    // FIRESTORE: deneyler canlı dinlenir; biri onaya gönderince ya da onaylayınca herkeste güncellenir
    _deneyDinleyici?.cancel();
    _deneyDinleyici = _deneyServisi.deneyleriDinle().listen((liste) {
      deneyler = liste;
      notifyListeners();
          // FIRESTORE: kullanıcı listesi canlı dinlenir
    _kullaniciDinleyici?.cancel();
    _kullaniciDinleyici = _kullaniciServisi.kullanicilariDinle().listen((liste) {
      kullanicilar = liste;
      notifyListeners();
    });
    });


    _kisiyiGetir();
  }

  Future<void> _kisiyiGetir() async {
    try {
      kisi = await KullaniciServisi().mevcutKullanici();
    } catch (_) {
      // Okunamazsa kişi bilgisi boş kalır
    }
    kisiYukleniyor = false;
    notifyListeners();
  }

  // Alanları doğrudan değiştiren ekranlar (not, miktar, puan...) sonra bunu çağırır
  void degisti() => notifyListeners();

  void logEkle(String tur, String metin, {String? kullanici}) {
    loglar.insert(0, LogKaydi(DateTime.now(), kullanici ?? tamAd, tur, metin));
    notifyListeners();
  }

  // ---- Şişe okutma kuralları ----

  // Ürün deneye eklenebiliyorsa null, yoksa sebebi
  String? eklemeEngeli(Urun u) {
    if (u.sktGecti) return '${u.ad} kullanılamaz: son kullanma tarihi ${tarihYaz(u.skt)} idi.';
    if (u.depoda) return '${u.ad} Depo Dolap\'ta: önce yönetici aktif dolaba aktarmalı.';
    if (u.miktar <= 0) return '${u.ad} stokta kalmadı.';
    return null;
  }

  // Kamera/NFC henüz bağlı olmadığı için okutulan şişeyi taklit eder:
  // önce eklenebilen ürünleri, sonra engelli olanları sırayla "okur"
  int _taramaSirasi = 0;
  Urun? siradakiTarama(Set<String> eklenenler) {
    final kalan = urunler.where((u) => !eklenenler.contains(u.id)).toList();
    if (kalan.isEmpty) return null;
    final uygun = kalan.where((u) => eklemeEngeli(u) == null).toList();
    if (uygun.isNotEmpty) return uygun.first;
    return kalan[_taramaSirasi++ % kalan.length];
  }

  // Onay isteyen ürünler: tehlike sınıfı olanlar ve birlikte tehlikeli eşleşenler
  List<Urun> tehlikeliler(List<Urun> secilen) {
    final idler = {for (final u in secilen) u.id};
    return secilen
        .where((u) =>
            u.tehlikeli ||
            u.tehlikeliEslesmeler.any(idler.contains) ||
            secilen.any((d) => d.tehlikeliEslesmeler.contains(u.id)))
        .toList();
  }

  // ---- Deney akışı ----

  // Tehlikeli madde varsa onaya gider, yoksa hemen başlar
  Deney deneyOlustur(String ad, List<Urun> secilen) {
    final tehlikeli = tehlikeliler(secilen);
    final onayLazim = tehlikeli.isNotEmpty;
    final deney = Deney(
      id: _deneyServisi.yeniId(), // FIRESTORE: belge id'si önceden alınır
      baslatanUid: '${kisi?['uid'] ?? ''}',
      ad: ad,
      ogretmen: tamAd,
      malzemeler: [for (final u in secilen) DeneyMalzemesi.urunden(u)],
      baslangic: DateTime.now(),
      durum: onayLazim ? DeneyDurumu.onayBekliyor : DeneyDurumu.aktif,
      tehlikeliler: [for (final u in tehlikeli) u.ad],
      sonKarar: onayLazim ? DateTime.now().add(onaySuresi) : null,
    );
    deneyler.insert(0, deney);
    _deneyServisi.kaydet(deney); // FIRESTORE: yeni deney yazılır
    if (onayLazim) {
      Timer(onaySuresi, () => _ikincilYetkiliyeAktar(deney));
      logEkle('Onay', '"$ad" yönetici onayına gönderildi.');
    } else {
      logEkle('Deney', '"$ad" başlatıldı.');
    }
    return deney;
  }

  void _ikincilYetkiliyeAktar(Deney d) {
    if (!bekleyenler.contains(d)) return; // karar verilmiş
    // Firestore'dan gelen güncel nesneyi işaretle
    for (final x in bekleyenler.where((x) => x == d)) {
      x.aktarildi = true;
    }
    logEkle('Onay', '"${d.ad}" için 60 saniyede karar verilmedi, ikincil yetkiliye aktarıldı.',
        kullanici: 'Sistem');
  }

  // Yönetici her zaman, ikincil yetkili öğretmen yalnızca süre dolunca ve
  // başkasının deneyi için karar verebilir
  bool kararVerebilir(Deney d) =>
      yonetici || (d.aktarildi && kisi?['ikincilYetki'] == true && d.ogretmen != tamAd);

  void kararVer(Deney d, bool onaylandi) {
    if (!bekleyenler.contains(d)) return; // ilk karar geçerlidir
    if (onaylandi) {
      d.durum = DeneyDurumu.aktif;
      _deneyServisi.kaydet(d); // FIRESTORE: deney aktif olur
    } else {
      deneyler.remove(d);
      _deneyServisi.sil(d); // FIRESTORE: reddedilen deney silinir
    }
    logEkle('Onay', '"${d.ad}" ${onaylandi ? 'onaylandı' : 'reddedildi'}.');
  }

  void talebiGeriCek(Deney d) {
    deneyler.remove(d);
    _deneyServisi.sil(d); // FIRESTORE: geri çekilen talep silinir
    logEkle('Onay', '"${d.ad}" onay talebi geri çekildi.');
  }

  Urun? malzemeninUrunu(DeneyMalzemesi m) {
    for (final u in urunler) {
      if (m.urunId.isNotEmpty ? u.id == m.urunId : u.qrKod == m.qrKod && m.qrKod.isNotEmpty) return u;
    }
    return null;
  }

  // Bitirmeye engel varsa sebebi, yoksa null
  String? bitirmeEngeli(Deney d) {
    if (d.ad.trim().isEmpty) return 'Deney adını yaz.';
    for (final m in d.malzemeler) {
      final u = malzemeninUrunu(m);
      if (u != null && m.temelMiktar > u.miktar) {
        return '${m.ad} için stokta yalnızca ${u.miktarYaz(u.miktar)} var.';
      }
    }
    if (d.basarili == null) return 'Deney sonucunu seç.';
    if (d.sinif == null) return 'Sınıfı seç.';
    if (d.sureDk == 0) return 'Deney süresini gir.';
    return null;
  }

  // Miktarları stoktan düşer ve deneyi geçmişe ekler
  void deneyiBitir(Deney d) {
    for (final m in d.malzemeler) {
      final u = malzemeninUrunu(m);
      if (u == null || m.miktar == 0) continue;
      _urunServisi.stokDus(u.id, m.temelMiktar); // FIRESTORE: stoktan düşer
      logEkle('Stok', '${m.ad}: ${m.miktarYazisi} kullanıldı.');
    }
    d.sureDk ??= d.gecenDakika;
    d.bitis = DateTime.now();
    d.durum = DeneyDurumu.tamamlandi;
    if (d.id.isNotEmpty) _deneyServisi.kaydet(d); // FIRESTORE: sonuç, puan, süre, not kaydedilir

    // Puan, kütüphanedeki aynı deneyin ortalamasına katılır
    final hazir = hazirBul(d.ad);
    if (hazir != null && d.puan > 0) {
      hazir.puan = (hazir.puan * hazir.degerlendirme + d.puan) / (hazir.degerlendirme + 1);
      hazir.degerlendirme++;
    }
    logEkle('Deney', '"${d.ad}" ${d.basarili! ? 'başarılı' : 'başarısız'} olarak tamamlandı.');
  }

  // ---- Deney kütüphanesi ----

  HazirDeney? hazirBul(String ad) {
    for (final h in hazirDeneyler) {
      if (aramaMetni(h.ad) == aramaMetni(ad)) return h;
    }
    return null;
  }

  Deney? sonDeneme(String ad) {
    for (final d in gecmis) {
      if (aramaMetni(d.ad) == aramaMetni(ad)) return d;
    }
    return null;
  }

  // Malzemeyi karşılayan ürün: adı aynı, tarihi geçmemiş ve yeterli stok
  Urun? stoktaBul(DeneyMalzemesi m) {
    final uygun = urunler.where((u) =>
        aramaMetni(u.ad).startsWith(aramaMetni(m.ad)) && !u.sktGecti && u.miktar >= max(m.temelMiktar, 0.01));
    // Aktif dolaptaki varsa onu tercih et
    for (final u in uygun) {
      if (!u.depoda) return u;
    }
    return uygun.isEmpty ? null : uygun.first;
  }

  int eksikSayisi(List<DeneyMalzemesi> malzemeler) => malzemeler.where((m) => stoktaBul(m) == null).length;

  // ---- Depodan aktif dolaba aktarım ----

  void aktarimIste(Urun u) {
    aktarimIstenen.add(u.id);
    logEkle('Stok', '${u.ad} için aktif dolaba aktarım istendi.');
  }

  void aktifDolabaAl(Urun u) {
    aktarimIstenen.remove(u.id);
    _urunServisi.aktifDolabaAl(u.id); // FIRESTORE: ürün aktif dolaba taşınır
    logEkle('Stok', '${u.ad} aktif dolaba aktarıldı.');
  }

  
    // 10001, 10002... (giriş e-postası bu numaradan üretilir)
  String siradakiNo(String rol) {
    var enBuyuk = 10000;
    for (final k in kullanicilar) {
      enBuyuk = max(enBuyuk, int.tryParse(k.no) ?? 0);
    }
    return '${enBuyuk + 1}';
  }

  // FIRESTORE: yeni kullanıcıyı kaydeder, geçici kodu döner
  Future<String> kullaniciEkle(Kullanici k) async {
    final kod = await _kullaniciServisi.kullaniciEkle(
      no: k.no,
      ad: k.ad,
      soyad: k.soyad,
      rol: k.rol,
      ikincilYetki: k.ikincilYetki,
    );
    logEkle('Kullanıcı', '${k.tamAd} (${k.no}) hesabı oluşturuldu.');
    return kod;
  }

  // FIRESTORE: ad, soyad, ikincil yetki güncellenir
  void kullaniciGuncelle(Kullanici k) {
    _kullaniciServisi.guncelle(k);
    logEkle('Kullanıcı', '${k.tamAd} (${k.no}) güncellendi.');
  }
  String geciciKodUret() => '${100000 + Random.secure().nextInt(900000)}';

  // ---- QR etiketleri ----

  // Kullanılmamış sıradaki kodlar: LBY-00428, LBY-00429...
  List<String> etiketUret(int adet) {
    var enBuyuk = 427; // LBY-00427 okutma örneğinde kullanılıyor
    for (final kod in [...urunler.map((u) => u.qrKod), ...bosEtiketler]) {
      enBuyuk = max(enBuyuk, int.tryParse(kod.replaceFirst('LBY-', '')) ?? 0);
    }
    final yeni = [for (var i = 1; i <= adet; i++) 'LBY-${'${enBuyuk + i}'.padLeft(5, '0')}'];
    bosEtiketler = [...bosEtiketler, ...yeni];
    logEkle('QR', '$adet boş etiket üretildi (${yeni.first} – ${yeni.last}).');
    return yeni;
  }

  // ---- Figma'daki örnekler ----
  // (Deneyler artık Firestore'dan geliyor; aşağıdaki örnek deneyler ilk dinleme gelene kadar görünür)

  void _ornekVerileriKur() {
    final simdi = DateTime.now();
    DateTime once(int gun, int saat, int dk) => DateTime(simdi.year, simdi.month, simdi.day - gun, saat, dk);

    DeneyMalzemesi m(String ad, String qr, double miktar, String birim, String tehlike, [String kon = '']) =>
        DeneyMalzemesi(qrKod: qr, ad: ad, miktar: miktar, birim: birim, tehlike: tehlike, konsantrasyon: kon);
    DeneyMalzemesi asetik() => m('Asetik Asit', 'LBY-00423', 25, 'mL', 'Aşındırıcı', '%99');
    DeneyMalzemesi etanol() => m('Etanol', 'LBY-00425', 10, 'mL', 'Yanıcı', '%96');
    DeneyMalzemesi naoh() => m('Sodyum Hidroksit', 'LBY-00426', 2, 'gr', 'Aşındırıcı', 'Katı');
    DeneyMalzemesi bakir() => m('Bakır(II) Sülfat', 'LBY-00424', 5, 'gr', 'Çevreye zararlı', 'Katı');
    DeneyMalzemesi lityum() => m('Lityum Klorür', '', 2, 'gr', 'Toksik', 'Katı');
    DeneyMalzemesi peroksit() => m('Hidrojen Peroksit', 'LBY-00421', 50, 'mL', 'Oksitleyici', '%30');

    hazirDeneyler = [
      HazirDeney(
        ad: 'Asit–Baz Titrasyonu',
        aciklama: 'Derişimi bilinmeyen asit çözeltisi, derişimi bilinen bazla nötrleştirilerek bulunur.',
        sinif: '10. sınıf', ortSure: 30, puan: 4.8, degerlendirme: 24,
        malzemeler: [asetik(), naoh(), etanol()], gerecler: ['Beher', 'Pipet', 'Büret'],
      ),
      HazirDeney(
        ad: 'Alev Testi',
        aciklama: 'Metal tuzlarının alevde verdiği renklerden hangi metali içerdikleri belirlenir.',
        sinif: '9. sınıf', ortSure: 20, puan: 4.6, degerlendirme: 18,
        malzemeler: [bakir(), lityum(), naoh(), etanol()], gerecler: ['Bek alevi', 'Tel halka'],
      ),
      HazirDeney(
        ad: 'Hidrojen Peroksitin Ayrışması',
        aciklama: 'Katalizörün tepkime hızına etkisi, açığa çıkan oksijen gazıyla gözlenir.',
        sinif: '11. sınıf', ortSure: 35, puan: 4.7, degerlendirme: 16,
        malzemeler: [peroksit(), etanol()], gerecler: ['Beher', 'Mezür'],
      ),
      HazirDeney(
        ad: 'Sabun Yapımı',
        aciklama: 'Yağın sodyum hidroksitle tepkimesinden sabun elde edilir.',
        sinif: '12. sınıf', ortSure: 45, puan: 4.2, degerlendirme: 11,
        malzemeler: [naoh(), etanol()], gerecler: ['Beher', 'Termometre'],
      ),
    ];

    deneyler = [
      Deney(
        ad: 'Asit–Baz Titrasyonu', ogretmen: 'Elif Yılmaz',
        malzemeler: [asetik(), etanol(), naoh()],
        baslangic: simdi.subtract(const Duration(minutes: 35)),
        tehlikeliler: ['Asetik Asit', 'Etanol', 'Sodyum Hidroksit'],
        puan: 4, sinif: '10. sınıf',
      ),
      Deney(
        ad: 'Alev Testi', ogretmen: 'Elif Yılmaz', durum: DeneyDurumu.tamamlandi,
        malzemeler: [bakir(), lityum(), naoh(), etanol()],
        baslangic: once(1, 11, 10), bitis: once(1, 11, 30),
        puan: 4, basarili: false, sinif: '9. sınıf', sureDk: 20,
        not: 'Alev rengi net görünmedi, tel halka her denemeden önce temizlenmeli.',
      ),
      Deney(
        ad: 'Asit–Baz Titrasyonu', ogretmen: 'Elif Yılmaz', durum: DeneyDurumu.tamamlandi,
        malzemeler: [asetik(), naoh(), etanol()],
        baslangic: once(6, 10, 15), bitis: once(6, 10, 45),
        puan: 5, basarili: true, sinif: '10. sınıf', sureDk: 30,
      ),
      Deney(
        ad: 'Hidrojen Peroksitin Ayrışması', ogretmen: 'Elif Yılmaz', durum: DeneyDurumu.tamamlandi,
        malzemeler: [peroksit(), etanol()],
        baslangic: once(35, 13, 20), bitis: once(35, 13, 55),
        puan: 5, basarili: true, sinif: '11. sınıf', sureDk: 35,
      ),
    ];

    kullanicilar = [
      Kullanici(no: 'M10001', ad: 'Selin', soyad: 'Aksoy', rol: 'Yönetici'),
      Kullanici(no: 'T11001', ad: 'Selin', soyad: 'Can', rol: 'Öğretmen', ikincilYetki: true),
    ];

    loglar = [
      LogKaydi(simdi.subtract(const Duration(minutes: 35)), 'Selin Aksoy', 'Onay', '"Asit–Baz Titrasyonu" onaylandı.'),
      LogKaydi(once(1, 11, 30), 'Elif Yılmaz', 'Deney', '"Alev Testi" başarısız olarak tamamlandı.'),
      LogKaydi(once(1, 9, 5), 'Selin Aksoy', 'Ürün', 'Etanol envantere eklendi.'),
      LogKaydi(once(6, 10, 45), 'Elif Yılmaz', 'Deney', '"Asit–Baz Titrasyonu" başarılı olarak tamamlandı.'),
      LogKaydi(once(9, 14, 20), 'Selin Aksoy', 'Kullanıcı', 'Selin Can (T11001) hesabı oluşturuldu.'),
    ];

    notlar = [
      Not('Titrasyon için', 'Büretleri önce saf suyla, sonra çözeltiyle çalkala.', once(1, 12, 0)),
      Not('Alınacaklar', 'Lityum klorür bitti, yöneticiye söyle.', once(3, 9, 30)),
    ];
    yapilacaklar = [
      Yapilacak('Titrasyon notlarını tamamla'),
      Yapilacak('pH metreyi kontrol et', tamam: true),
    ];
    planlar = [
      Plan('Alev Testi', DateTime(simdi.year, simdi.month, simdi.day + 2, 10, 30)),
      Plan('Sabun Yapımı', DateTime(simdi.year, simdi.month, simdi.day + 6, 13, 0)),
    ];
  }
}