import 'package:cloud_firestore/cloud_firestore.dart';

const tehlikeSiniflari = [
  'Oksitleyici', 'Aşındırıcı', 'Yanıcı', 'Toksik', 'Çevreye zararlı', 'Tehlikesiz',
];

// Firestore'daki "urunler" koleksiyonundaki bir belgenin Dart karşılığı
class Urun {
  final String id;
  final String ad;
  final String formul;
  final String casNo;
  final String qrKod;
  final String konsantrasyon;
  final String konum; // 'Aktif Dolap' veya 'Depo Dolap'
  final double miktar; // mevcut stok
  final double baslangicMiktari;
  final double kritikSeviye;
  final String birim; // 'mL' veya 'g'
  final DateTime skt;
  final String tehlike;
  final bool onayGerekli; // yönetici aktarımı gerekli mi
  final String not;
  final List<String> tehlikeliEslesmeler; // birlikte tehlikeli olduğu ürünlerin id'leri

  Urun({
    this.id = '',
    required this.ad,
    required this.formul,
    required this.casNo,
    required this.qrKod,
    required this.konsantrasyon,
    required this.konum,
    required this.miktar,
    required this.baslangicMiktari,
    required this.kritikSeviye,
    required this.birim,
    required this.skt,
    required this.tehlike,
    this.onayGerekli = false,
    this.not = '',
    this.tehlikeliEslesmeler = const [],
  });

  // SKT'ye 30 gün veya daha az kaldıysa (ya da geçtiyse)
  bool get sktYaklasiyor => skt.difference(DateTime.now()).inDays <= 30;

  // SKT günü geçtiyse (son gün hâlâ kullanılabilir)
  bool get sktGecti => DateTime.now().isAfter(DateTime(skt.year, skt.month, skt.day + 1));

  // Stok kritik seviyeye indiyse
  bool get stokKritik => miktar <= kritikSeviye;

  // Deneyde kullanılınca yönetici onayı isteyen ürün
  bool get tehlikeli => tehlike.isNotEmpty && tehlike != 'Tehlikesiz';

  bool get depoda => konum == 'Depo Dolap';

  // Aynı ürünün miktarı veya dolabı değişmiş hâli
  Urun degistir({double? miktar, String? konum, bool? onayGerekli}) {
    return Urun(
      id: id, ad: ad, formul: formul, casNo: casNo, qrKod: qrKod,
      konsantrasyon: konsantrasyon, baslangicMiktari: baslangicMiktari,
      kritikSeviye: kritikSeviye, birim: birim, skt: skt, tehlike: tehlike,
      not: not, tehlikeliEslesmeler: tehlikeliEslesmeler,
      miktar: miktar ?? this.miktar,
      konum: konum ?? this.konum,
      onayGerekli: onayGerekli ?? this.onayGerekli,
    );
  }

  // 240.0 -> "240 mL"
  String miktarYaz(double deger) {
    final sayi = deger % 1 == 0 ? deger.toInt().toString() : deger.toString();
    return '$sayi $birim';
  }

  // Firestore'dan okurken: belge -> Urun
  factory Urun.fromFirestore(DocumentSnapshot<Map<String, dynamic>> belge) {
    final v = belge.data()!;
    return Urun(
      id: belge.id,
      ad: v['ad'] ?? '',
      formul: v['formul'] ?? '',
      casNo: v['casNo'] ?? '',
      qrKod: v['qrKod'] ?? '',
      konsantrasyon: v['konsantrasyon'] ?? '',
      konum: v['konum'] ?? '',
      miktar: (v['miktar'] ?? 0).toDouble(),
      baslangicMiktari: (v['baslangicMiktari'] ?? 0).toDouble(),
      kritikSeviye: (v['kritikSeviye'] ?? 0).toDouble(),
      birim: v['birim'] ?? '',
      skt: (v['skt'] as Timestamp).toDate(),
      tehlike: v['tehlike'] ?? '',
      onayGerekli: v['onayGerekli'] ?? false,
      not: v['not'] ?? '',
      tehlikeliEslesmeler: List<String>.from(v['tehlikeliEslesmeler'] ?? []),
    );
  }

  // Firestore'a yazarken: Urun -> belge
  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'formul': formul,
      'casNo': casNo,
      'qrKod': qrKod,
      'konsantrasyon': konsantrasyon,
      'konum': konum,
      'miktar': miktar,
      'baslangicMiktari': baslangicMiktari,
      'kritikSeviye': kritikSeviye,
      'birim': birim,
      'skt': Timestamp.fromDate(skt),
      'tehlike': tehlike,
      'onayGerekli': onayGerekli,
      'not': not,
      'tehlikeliEslesmeler': tehlikeliEslesmeler,
    };
  }
}