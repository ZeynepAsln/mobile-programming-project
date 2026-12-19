import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/ilk_kurulum.dart';
import 'package:lab_app/main.dart';
import 'package:lab_app/parcalar/alt_menu.dart';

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
    // GEÇİCİ: geliştirirken iki alan da boşsa giriş yapmadan ana sayfayı aç.
    // Yalnızca debug modda çalışır. Giriş tamamlanınca bu bloğu sil.
    if (kDebugMode && _no.text.trim().isEmpty && _sifre.text.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(settings: const RouteSettings(name: anaRota), builder: (_) => const AnaIskelet()),
      );
      return;
    }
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
      backgroundColor: AppColors.girisZemin,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            labyBaslik(),
            const SizedBox(height: 48),
            girisKarti(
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
                      suffixIcon: gozButonu(_sifreGizli, () => setState(() => _sifreGizli = !_sifreGizli)),
                    ),
                  ),
                  if (_hata != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_hata!, style: const TextStyle(color: AppColors.uyari)),
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _yukleniyor ? null : _girisYap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.koyuYesil,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
            const SizedBox(height: 28),
            Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IlkKurulum()),
                ),
                style: TextButton.styleFrom(foregroundColor: AppColors.koyuYesil),
                child: const Text.rich(
                  TextSpan(
                    text: 'İlk kez mi giriyorsun? ',
                    children: [
                      TextSpan(
                        text: 'Geçici kodla hesabını aç',
                        style: TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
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
        child: const Icon(Icons.science_outlined, color: AppColors.koyuYesil, size: 20),
      ),
      const SizedBox(width: 10),
      const Text('Laby', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
      const Spacer(),
      if (sagYazi != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppColors.krem, borderRadius: BorderRadius.circular(20)),
          child: Text(sagYazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        ),
    ],
  );
}

// Figma'daki hafif eğik, bantla tutturulmuş krem kart
Widget girisKarti({required Widget child}) {
  return Transform.rotate(
    angle: -0.018, // yaklaşık 1 derece sola
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          decoration: BoxDecoration(
            color: AppColors.krem,
            borderRadius: BorderRadius.circular(24),
            // Kartın altından görünen şeftali katman
            boxShadow: const [BoxShadow(color: Color(0xFFEFC2AC), offset: Offset(0, 6))],
          ),
          child: child,
        ),
        Positioned(
          top: -9,
          child: Transform.rotate(
            angle: 0.018, // bant düz dursun
            child: Container(width: 76, height: 18, color: AppColors.bant),
          ),
        ),
      ],
    ),
  );
}

// Şifre alanlarındaki göster/gizle butonu
Widget gozButonu(bool gizli, VoidCallback dokun) {
  return IconButton(
    onPressed: dokun,
    tooltip: gizli ? 'Şifreyi göster' : 'Şifreyi gizle',
    icon: Icon(gizli ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20, color: AppColors.griYazi),
  );
}

InputDecoration kutuStili(String ipucu, IconData ikon) {
  final kenar = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xFFE6E0D5)),
  );
  return InputDecoration(
    hintText: ipucu,
    hintStyle: const TextStyle(color: AppColors.griYazi),
    prefixIcon: Icon(ikon, size: 20, color: AppColors.griYazi),
    filled: true,
    fillColor: const Color(0xFFFFFEFA),
    border: kenar,
    enabledBorder: kenar,
    focusedBorder: kenar.copyWith(borderSide: const BorderSide(color: AppColors.vurguYesil, width: 1.5)),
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