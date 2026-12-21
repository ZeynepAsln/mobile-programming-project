import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_app/modeller/urun.dart';

// Deney başlatma ve onay kontrolü
class DeneyServisi {
  final _db = FirebaseFirestore.instance;

  // Seçilen ürünlerde onay gerektiren bir durum var mı?
  // Varsa sebeplerini (alt alta) döner, yoksa null
  String? onayGerekcesi(List<Urun> urunler) {
    final nedenler = <String>[];

    // 1) Yönetici aktarımı gerektiren ürünler
    for (final u in urunler) {
      if (u.onayGerekli) nedenler.add('${u.ad}: yönetici aktarımı gerekli');
    }

    // 2) Birlikte tehlikeli olan ikililer (her çift bir kez kontrol edilir)
    for (var i = 0; i < urunler.length; i++) {
      for (var j = i + 1; j < urunler.length; j++) {
        final a = urunler[i], b = urunler[j];
        if (a.tehlikeliEslesmeler.contains(b.id) || b.tehlikeliEslesmeler.contains(a.id)) {
          nedenler.add('${a.ad} + ${b.ad}: tehlikeli birleşim');
        }
      }
    }
    return nedenler.isEmpty ? null : nedenler.join('\n');
  }

  // Deneyi kaydeder; onay gerekiyorsa onay isteği de oluşturur.
  // Deneyin durumunu döner: 'devam_ediyor' ya da 'onay_bekliyor'
  Future<String> deneyBaslat({
    required String ad,
    required List<Urun> urunler,
    required Map<String, dynamic> kullanici,
  }) async {
    final gerekce = onayGerekcesi(urunler);
    final durum = gerekce == null ? 'devam_ediyor' : 'onay_bekliyor';
    final isteyenAd = '${kullanici['ad'] ?? ''} ${kullanici['soyad'] ?? ''}'.trim();

    final batch = _db.batch(); // deney + onay isteği birlikte yazılır
    final deneyBelge = _db.collection('deneyler').doc();
    batch.set(deneyBelge, {
      'ad': ad,
      'baslatanUid': FirebaseAuth.instance.currentUser?.uid,
      'baslatanNo': kullanici['no'],
      'baslatanAd': isteyenAd,
      'urunIdleri': [for (final u in urunler) u.id],
      'urunAdlari': [for (final u in urunler) u.ad],
      'durum': durum,
      'baslangic': FieldValue.serverTimestamp(),
    });

    if (gerekce != null) {
      batch.set(_db.collection('onayIstekleri').doc(), {
        'deneyId': deneyBelge.id,
        'deneyAdi': ad,
        'isteyenNo': kullanici['no'],
        'isteyenAd': isteyenAd,
        'gerekce': gerekce,
        'durum': 'bekliyor',
        'olusturma': FieldValue.serverTimestamp(),
        'sonGecerlilik': Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 30))),
      });
    }

    await batch.commit();
    return durum;
  }
}