import 'package:cloud_firestore/cloud_firestore.dart';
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

  // Firestore'a yazarken / okurken
  Map<String, dynamic> toMap() => {
        'urunId': urunId,
        'qrKod': qrKod,
        'ad': ad,
        'konsantrasyon': konsantrasyon,
        'tehlike': tehlike,
        'miktar': miktar,
        'birim': birim,
      };

  factory DeneyMalzemesi.fromMap(Map<String, dynamic> v) => DeneyMalzemesi(
        urunId: v['urunId'] ?? '',
        qrKod: v['qrKod'] ?? '',
        ad: v['ad'] ?? '',
        konsantrasyon: v['konsantrasyon'] ?? '',
        tehlike: v['tehlike'] ?? '',
        miktar: (v['miktar'] ?? 0).toDouble(),
        birim: v['birim'] ?? 'mL',
      );
}

// 25.0 -> "25", 2.5 -> "2,5"
String sayiYaz(double s) => s % 1 == 0 ? '${s.toInt()}' : '$s'.replaceAll('.', ',');

enum DeneyDurumu { onayBekliyor, aktif, tamamlandi }

class Deney {
  String id; // Firestore belge id'si (örnek kayıtlarda boş)
  String baslatanUid; // deneyi başlatan kişinin hesabı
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
    this.id = '',
    this.baslatanUid = '',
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

  // Firestore'dan yeni gelen nesne eskisinin yerini alınca da "aynı deney" sayılsın diye
  // iki deney id'leri aynıysa eşit kabul edilir
  @override
  bool operator ==(Object other) =>
      other is Deney && (id.isNotEmpty ? id == other.id : identical(this, other));

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : identityHashCode(this);

  Map<String, dynamic> toMap() => {
        'baslatanUid': baslatanUid,
        'ad': ad,
        'ogretmen': ogretmen,
        'malzemeler': [for (final m in malzemeler) m.toMap()],
        'baslangic': Timestamp.fromDate(baslangic),
        'durum': durum.name, // onayBekliyor, aktif, tamamlandi
        'tehlikeliler': tehlikeliler,
        'sonKarar': sonKarar == null ? null : Timestamp.fromDate(sonKarar!),
        'puan': puan,
        'basarili': basarili,
        'sinif': sinif,
        'sureDk': sureDk,
        'not': not,
        'bitis': bitis == null ? null : Timestamp.fromDate(bitis!),
      };

  factory Deney.fromFirestore(DocumentSnapshot<Map<String, dynamic>> belge) {
    final v = belge.data()!;
    final durum = DeneyDurumu.values.firstWhere(
      (d) => d.name == v['durum'],
      orElse: () => DeneyDurumu.aktif,
    );
    final sonKarar = (v['sonKarar'] as Timestamp?)?.toDate();
    return Deney(
      id: belge.id,
      baslatanUid: v['baslatanUid'] ?? '',
      ad: v['ad'] ?? '',
      ogretmen: v['ogretmen'] ?? '',
      malzemeler: [
        for (final m in (v['malzemeler'] as List? ?? []))
          DeneyMalzemesi.fromMap(Map<String, dynamic>.from(m as Map)),
      ],
      baslangic: (v['baslangic'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durum: durum,
      tehlikeliler: List<String>.from(v['tehlikeliler'] ?? []),
      sonKarar: sonKarar,
      // Süre dolmuş ve hâlâ bekliyorsa ikincil yetkiliye geçmiş sayılır
      aktarildi: durum == DeneyDurumu.onayBekliyor && sonKarar != null && DateTime.now().isAfter(sonKarar),
      puan: (v['puan'] ?? 0) as int,
      basarili: v['basarili'] as bool?,
      sinif: v['sinif'] as String?,
      sureDk: v['sureDk'] as int?,
      not: v['not'] ?? '',
      bitis: (v['bitis'] as Timestamp?)?.toDate(),
    );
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