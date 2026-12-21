import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lab_app/modeller/urun.dart';

// Ürünlerle ilgili tüm Firestore işlemleri burada
class UrunServisi {
  final _koleksiyon = FirebaseFirestore.instance.collection('urunler');

  // Ürünleri canlı dinler: Firestore'da bir şey değişince liste kendiliğinden güncellenir
  Stream<List<Urun>> urunleriDinle() {
    return _koleksiyon.snapshots().map(
          (sorgu) => sorgu.docs.map((belge) => Urun.fromFirestore(belge)).toList(),
        );
  }

  // Yeni ürünü kaydeder; tehlikeli eşleşmeleri iki yönlü işler
  Future<void> urunEkle(Urun urun) async {
    final batch = FirebaseFirestore.instance.batch();
    final yeniBelge = _koleksiyon.doc(); // yeni, boş bir belge (id'si otomatik)
    batch.set(yeniBelge, urun.toMap());

    // Seçilen her ürünün listesine de bu yeni ürünü ekle
    for (final digerId in urun.tehlikeliEslesmeler) {
      batch.update(_koleksiyon.doc(digerId), {
        'tehlikeliEslesmeler': FieldValue.arrayUnion([yeniBelge.id]),
      });
    }
    await batch.commit();
  }
  // Deney bitince kullanılan miktarı stoktan düşer
  Future<void> stokDus(String urunId, double miktar) {
    return _koleksiyon.doc(urunId).update({'miktar': FieldValue.increment(-miktar)});
  }

  // Depodaki ürünü aktif dolaba alır, artık yönetici aktarımı gerekmez
  Future<void> aktifDolabaAl(String urunId) {
    return _koleksiyon.doc(urunId).update({'konum': 'Aktif Dolap', 'onayGerekli': false});
  }

  // Boş veritabanına Figma'daki örnek ürünleri ekler (bir kez kullanılır)
  Future<void> ornekUrunleriEkle() async {
    final ornekler = [
      Urun(ad: 'Hidrojen Peroksit %30', formul: 'H₂O₂', casNo: '7722-84-1', qrKod: 'LBY-00421',
          konsantrasyon: '%30', konum: 'Aktif Dolap', miktar: 240, baslangicMiktari: 500,
          kritikSeviye: 100, birim: 'mL', skt: DateTime(2026, 11, 18), tehlike: 'Oksitleyici',
          not: 'Işıktan uzakta saklanmalı.'),
      Urun(ad: 'Sodyum Hipoklorit', formul: 'NaOCl', casNo: '7681-52-9', qrKod: 'LBY-00422',
          konsantrasyon: '%5', konum: 'Aktif Dolap', miktar: 300, baslangicMiktari: 1000,
          kritikSeviye: 100, birim: 'mL', skt: DateTime(2026, 11, 27), tehlike: 'Aşındırıcı'),
      Urun(ad: 'Asetik Asit', formul: 'CH₃COOH', casNo: '64-19-7', qrKod: 'LBY-00423',
          konsantrasyon: '%99', konum: 'Aktif Dolap', miktar: 500, baslangicMiktari: 1000,
          kritikSeviye: 150, birim: 'mL', skt: DateTime(2027, 3, 14), tehlike: 'Aşındırıcı'),
      Urun(ad: 'Bakır(II) Sülfat', formul: 'CuSO₄', casNo: '7758-98-7', qrKod: 'LBY-00424',
          konsantrasyon: 'Katı', konum: 'Depo Dolap', miktar: 320, baslangicMiktari: 500,
          kritikSeviye: 100, birim: 'g', skt: DateTime(2028, 1, 10), tehlike: 'Çevreye zararlı',
          onayGerekli: true),
      Urun(ad: 'Etanol', formul: 'C₂H₅OH', casNo: '64-17-5', qrKod: 'LBY-00425',
          konsantrasyon: '%96', konum: 'Aktif Dolap', miktar: 120, baslangicMiktari: 1000,
          kritikSeviye: 150, birim: 'mL', skt: DateTime(2027, 5, 2), tehlike: 'Yanıcı'),
      Urun(ad: 'Sodyum Hidroksit', formul: 'NaOH', casNo: '1310-73-2', qrKod: 'LBY-00426',
          konsantrasyon: 'Katı', konum: 'Depo Dolap', miktar: 460, baslangicMiktari: 1000,
          kritikSeviye: 100, birim: 'g', skt: DateTime(2028, 6, 1), tehlike: 'Aşındırıcı',
          onayGerekli: true),
    ];

    // batch: hepsini tek seferde yazar (ya hepsi eklenir ya hiçbiri)
    final batch = FirebaseFirestore.instance.batch();
    for (final urun in ornekler) {
      batch.set(_koleksiyon.doc(), urun.toMap());
    }
    await batch.commit();
  }
}