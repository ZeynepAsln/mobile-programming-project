import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lab_app/modeller/deney.dart';

// Deneylerle ilgili tüm Firestore işlemleri
class DeneyServisi {
  final _koleksiyon = FirebaseFirestore.instance.collection('deneyler');

  // Tüm deneyleri canlı dinler (en yeni başta)
  Stream<List<Deney>> deneyleriDinle() {
    return _koleksiyon.snapshots().map((s) {
      final liste = s.docs.map((b) => Deney.fromFirestore(b)).toList();
      liste.sort((a, b) => b.baslangic.compareTo(a.baslangic));
      return liste;
    });
  }

  // Yazmadan önce yeni bir belge id'si alır (deney hemen ekranda görünebilsin diye)
  String yeniId() => _koleksiyon.doc().id;

  // Deneyi kaydeder: yoksa oluşturur, varsa üzerine yazar
  Future<void> kaydet(Deney d) => _koleksiyon.doc(d.id).set(d.toMap());

  Future<void> sil(Deney d) => _koleksiyon.doc(d.id).delete();
}