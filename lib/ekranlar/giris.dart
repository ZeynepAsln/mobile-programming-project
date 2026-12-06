import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/ilk_kurulum.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _servis = KullaniciServisi();
  final _no = TextEditingController();
  final _sifre = TextEditingController();
  bool _sifreGizli = true;
  bool _yukleniyor = false;
  String? _hata;

  @override
  void dispose() {
    _no.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (_no.text.trim().isEmpty || _sifre.text.isEmpty) {
      setState(() => _hata = 'Kullanıcı numarası ve şifre gerekli.');
      return;
    }
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      await _servis.girisYap(_no.text, _sifre.text);
      // Başarılı olursa main.dart giriş yapıldığını görür ve ana sayfayı açar
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _hata = authHataMesaji(e.code));
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.naneYesili,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            labyBaslik(),
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAF2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Giriş yap',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.koyuYesil)),
                  const SizedBox(height: 6),
                  const Text('Kullanıcı numaran ve şifrenle devam et.', style: TextStyle(color: AppColors.griYazi)),
                  const SizedBox(height: 20),
                  const Text('Kullanıcı numarası', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _no,
                    keyboardType: TextInputType.number,
                    decoration: kutuStili('Örn. 10427', Icons.badge_outlined),
                  ),
                  const SizedBox(height: 16),
                  const Text('Şifre', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _sifre,
                    obscureText: _sifreGizli,
                    decoration: kutuStili('Şifreni gir', Icons.lock_outline).copyWith(
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _sifreGizli = !_sifreGizli),
                        icon: Icon(_sifreGizli ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      ),
                    ),
                  ),
                  if (_hata != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_hata!, style: const TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _yukleniyor ? null : _girisYap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.koyuYesil,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _yukleniyor
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Giriş yap'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IlkKurulum()),
                ),
                child: const Text('İlk kez mi giriyorsun? Geçici kodla hesabını aç'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Giriş ekranlarında ortak kullanılan parçalar ----

// Üstteki "Laby" logosu; sağYazi verilirse sağda küçük bir etiket gösterir
Widget labyBaslik({String? sagYazi}) {
  return Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(color: AppColors.turuncu, shape: BoxShape.circle),
        child: const Icon(Icons.science_outlined, color: Colors.white, size: 20),
      ),
      const SizedBox(width: 10),
      const Text('Laby', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
      const Spacer(),
      if (sagYazi != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Text(sagYazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        ),
    ],
  );
}

InputDecoration kutuStili(String ipucu, IconData ikon) {
  final kenar = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: Colors.grey.shade300),
  );
  return InputDecoration(
    hintText: ipucu,
    prefixIcon: Icon(ikon, size: 20),
    filled: true,
    fillColor: Colors.white,
    border: kenar,
    enabledBorder: kenar,
  );
}

// Firebase'in İngilizce hata kodlarını Türkçe mesaja çevirir
String authHataMesaji(String kod) {
  switch (kod) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Kullanıcı numarası ya da şifre hatalı.';
    case 'weak-password':
      return 'Şifre en az 6 karakter olmalı.';
    case 'email-already-in-use':
      return 'Bu hesap zaten açılmış, şifrenle giriş yap.';
    case 'too-many-requests':
      return 'Çok fazla deneme yapıldı, biraz sonra tekrar dene.';
    case 'network-request-failed':
      return 'İnternet bağlantını kontrol et.';
    default:
      return 'Bir hata oluştu ($kod).';
  }
}