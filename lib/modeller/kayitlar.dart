// Küçük kayıt türleri: kullanıcı, log, not, yapılacak ve takvim planı

class Kullanici {
  final String no; // 10001, 10002... (giriş e-postası bu numaradan üretilir)
  String ad;
  String soyad;
  final String rol; // 'Yönetici' veya 'Öğretmen'
  bool ikincilYetki; // süre dolunca onay verebilen öğretmen
  Kullanici({
    required this.no,
    required this.ad,
    required this.soyad,
    required this.rol,
    this.ikincilYetki = false,
  });

  String get tamAd => '$ad $soyad';

  // Firestore'daki "kullanicilar" belgesinden (belge adı = numara)
  factory Kullanici.fromMap(String no, Map<String, dynamic> v) => Kullanici(
        no: no,
        ad: v['ad'] ?? '',
        soyad: v['soyad'] ?? '',
        rol: v['rol'] ?? 'Öğretmen',
        ikincilYetki: v['ikincilYetki'] == true,
      );
}

class LogKaydi {
  final DateTime zaman;
  final String kullanici;
  final String tur; // 'Deney', 'Onay', 'Stok', 'Ürün', 'Kullanıcı', 'QR'
  final String metin;
  LogKaydi(this.zaman, this.kullanici, this.tur, this.metin);
}

class Not {
  String baslik;
  String metin;
  DateTime tarih;
  Not(this.baslik, this.metin, this.tarih);
}

class Yapilacak {
  String metin;
  bool tamam;
  Yapilacak(this.metin, {this.tamam = false});
}

class Plan {
  final String baslik;
  final DateTime zaman;
  Plan(this.baslik, this.zaman);
}