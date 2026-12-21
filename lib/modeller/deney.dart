import 'package:lab_app/modeller/urun.dart';

const siniflar = ['9. sınıf', '10. sınıf', '11. sınıf', '12. sınıf'];

// Bir deneyde kullanılan şişe ve miktarı
class DeneyMalzemesi {
  final String urunId; // örnek kayıtlarda boş olabilir, o zaman qrKod ile bulunur
  final String qrKod;
  final String ad;
  final String konsantrasyon;
  final String tehlike;
  double miktar;
  String birim;

  DeneyMalzemesi({
    this.urunId = '',
    required this.qrKod,
    required this.ad,
    this.konsantrasyon = '',
    this.tehlike = '',
    this.miktar = 0,
    required this.birim,
  });

  DeneyMalzemesi.urunden(Urun u)
      : urunId = u.id,
        qrKod = u.qrKod,
        ad = u.ad,
        konsantrasyon = u.konsantrasyon,
        tehlike = u.tehlike,
        miktar = 0,
        birim = u.birim == 'g' ? 'gr' : 'mL';

  // Sıvı mL/L, katı gr/kg ile ölçülür; böylece stoktan doğru miktar düşülür
  List<String> get birimler => birim == 'gr' || birim == 'kg' ? ['gr', 'kg'] : ['mL', 'L'];

  // Stokla karşılaştırmak için mL veya g cinsinden miktar
  double get temelMiktar => birim == 'L' || birim == 'kg' ? miktar * 1000 : miktar;

  String get miktarYazisi => '${sayiYaz(miktar)} $birim';
}

// 25.0 -> "25", 2.5 -> "2,5"
String sayiYaz(double s) => s % 1 == 0 ? '${s.toInt()}' : '$s'.replaceAll('.', ',');

enum DeneyDurumu { onayBekliyor, aktif, tamamlandi }

class Deney {
  String ad;
  final String ogretmen;
  final List<DeneyMalzemesi> malzemeler;
  final DateTime baslangic;
  DeneyDurumu durum;

  // Yönetici onayı
  final List<String> tehlikeliler; // onay ekranında listelenen malzeme adları
  DateTime? sonKarar; // 60 saniyenin dolacağı an
  bool aktarildi; // süre dolunca ikincil yetkiliye geçti

  // Deney Bilgileri ekranında doldurulanlar
  int puan;
  bool? basarili;
  String? sinif;
  int? sureDk; // boşsa başlangıçtan beri geçen süre kullanılır
  String not;
  DateTime? bitis;

  Deney({
    required this.ad,
    required this.ogretmen,
    required this.malzemeler,
    required this.baslangic,
    this.durum = DeneyDurumu.aktif,
    this.tehlikeliler = const [],
    this.sonKarar,
    this.aktarildi = false,
    this.puan = 0,
    this.basarili,
    this.sinif,
    this.sureDk,
    this.not = '',
    this.bitis,
  });

  int get gecenDakika => DateTime.now().difference(baslangic).inMinutes.clamp(1, 600);

  Duration get kalanSure {
    final kalan = sonKarar?.difference(DateTime.now()) ?? Duration.zero;
    return kalan.isNegative ? Duration.zero : kalan;
  }
}

// Kütüphanedeki hazır deney
class HazirDeney {
  final String ad;
  final String aciklama;
  final String sinif;
  final int ortSure;
  double puan; // ortalama puan
  int degerlendirme; // puan veren kişi sayısı
  final List<DeneyMalzemesi> malzemeler;
  final List<String> gerecler; // beher, pipet gibi stok takibi olmayanlar

  HazirDeney({
    required this.ad,
    required this.aciklama,
    required this.sinif,
    required this.ortSure,
    required this.puan,
    required this.degerlendirme,
    required this.malzemeler,
    required this.gerecler,
  });
}
