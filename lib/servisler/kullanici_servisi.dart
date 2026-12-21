import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Giriş, ilk kurulum, çıkış ve kullanıcı ekleme işlemleri
class KullaniciServisi {
  final _koleksiyon = FirebaseFirestore.instance.collection('kullanicilar');
  final _auth = FirebaseAuth.instance;

  // Firebase e-posta istediği için numarayı gizli bir adrese çeviriyoruz: 10001 -> 10001@laby.app
  String _eposta(String no) => '${no.trim()}@laby.app';

  // Giriş yapmış kullanıcıyı canlı dinler (null = kimse giriş yapmamış)
  Stream<User?> oturumDurumu() => _auth.authStateChanges();

  // Giriş yapmış kişinin Firestore kaydını getirir (ad, soyad, rol, no)
  Future<Map<String, dynamic>?> mevcutKullanici() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final sorgu = await _koleksiyon.where('uid', isEqualTo: uid).limit(1).get();
    if (sorgu.docs.isEmpty) return null;
    final belge = sorgu.docs.first;
    return {'no': belge.id, ...belge.data()};
  }

    // Bir sonraki boş kullanıcı numarası: en büyük numara + 1
  // (Kullanıcı sayısı az olduğu için hepsini okuyup en büyüğünü buluyoruz; index gerekmez)
  Future<String> siradakiNo() async {
    final sorgu = await _koleksiyon.get();
    var enBuyuk = 10000;
    for (final belge in sorgu.docs) {
      final no = int.tryParse(belge.id) ?? 0;
      if (no > enBuyuk) enBuyuk = no;
    }
    return '${enBuyuk + 1}';
  }

  // Yönetici yeni kullanıcı tanımlar; üretilen geçici kodu döner
  Future<String> kullaniciEkle({
    required String no,
    required String ad,
    required String soyad,
    required String rol,
    required bool ikincilYonetici,
  }) async {
    final kod = (100000 + Random.secure().nextInt(900000)).toString(); // 6 haneli
    final belge = _koleksiyon.doc(no);

    // Transaction: numara bu arada başkasına verildiyse kaydı ezmez, hata verir
    await FirebaseFirestore.instance.runTransaction((islem) async {
      final mevcut = await islem.get(belge);
      if (mevcut.exists) {
        throw Exception('Bu numara az önce kullanıldı, tekrar dene.');
      }
      islem.set(belge, {
        'ad': ad,
        'soyad': soyad,
        'rol': rol,
        'ikincilYonetici': ikincilYonetici,
        'geciciKod': kod,
        'hesapAcildi': false,
        'olusturma': FieldValue.serverTimestamp(),
      });
    });
    return kod;
  }

  // İlk kurulum, 1. adım: numara ve geçici kod doğru mu?
  // Sorun yoksa null, varsa hata mesajı döner
  Future<String?> geciciKoduDogrula(String no, String kod) async {
    final belge = await _koleksiyon.doc(no.trim()).get();
    if (!belge.exists) return 'Bu numarayla kayıtlı kullanıcı yok.';
    final v = belge.data()!;
    if (v['hesapAcildi'] == true) return 'Bu hesap zaten açılmış, şifrenle giriş yap.';
    if (v['geciciKod'] != kod.trim()) return 'Geçici kod hatalı.';
    return null;
  }

  // İlk kurulum, 2. adım: şifreyi oluşturur ve hesabı açar
  Future<void> sifreOlustur(String no, String sifre) async {
    final sonuc = await _auth.createUserWithEmailAndPassword(
      email: _eposta(no),
      password: sifre,
    );
    await _koleksiyon.doc(no.trim()).update({
      'hesapAcildi': true,
      'uid': sonuc.user!.uid,
      'geciciKod': FieldValue.delete(), // geçici kod artık geçersiz
    });
  }

  // Normal giriş: numara + şifre
  Future<void> girisYap(String no, String sifre) async {
    await _auth.signInWithEmailAndPassword(email: _eposta(no), password: sifre);
  }

  Future<void> cikisYap() async {
    await _auth.signOut();
  }
}