import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';

// İki aşama: 1) numara + geçici kod doğrulama  2) şifre oluşturma
class IlkKurulum extends StatefulWidget {
  const IlkKurulum({super.key});

  @override
  State<IlkKurulum> createState() => _IlkKurulumState();
}

class _IlkKurulumState extends State<IlkKurulum> {
  final _servis = KullaniciServisi();
  final _no = TextEditingController();
  final _kod = TextEditingController();
  final _sifre = TextEditingController();
  final _sifreTekrar = TextEditingController();
  bool _kodDogrulandi = false;
  bool _sifreGizli = true;
  bool _tekrarGizli = true;
  bool _yukleniyor = false;
  String? _hata;

  @override
  void dispose() {
    for (final k in [_no, _kod, _sifre, _sifreTekrar]) {
      k.dispose();
    }
    super.dispose();
  }

  // 1. aşama
  Future<void> _koduDogrula() async {
    if (_no.text.trim().isEmpty || _kod.text.trim().isEmpty) {
      setState(() => _hata = 'Kullanıcı numarası ve geçici kod gerekli.');
      return;
    }
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      final sorun = await _servis.geciciKoduDogrula(_no.text, _kod.text);
      if (!mounted) return;
      setState(() {
        if (sorun == null) {
          _kodDogrulandi = true;
        } else {
          _hata = sorun;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _hata = 'Bağlantı hatası: $e');
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  // 2. aşama
  Future<void> _sifreyiKaydet() async {
    if (_sifre.text.length < 6) {
      setState(() => _hata = 'Şifre en az 6 karakter olmalı.');
      return;
    }
    if (_sifre.text != _sifreTekrar.text) {
      setState(() => _hata = 'İki şifre aynı değil.');
      return;
    }
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      await _servis.sifreOlustur(_no.text, _sifre.text);
      if (!mounted) return;
      // Hesap açıldı ve giriş yapıldı: bu sayfayı kapat, ana sayfa görünsün
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _hata = authHataMesaji(e.code));
    } catch (e) {
      if (mounted) setState(() => _hata = 'Kaydedilemedi: $e');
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
            Align(alignment: Alignment.centerLeft, child: BackButton(color: AppColors.koyuYesil)),
            labyBaslik(sagYazi: _kodDogrulandi ? 'İlk kurulum · Son adım' : 'İlk kurulum'),
            const SizedBox(height: 32),
            girisKarti(child: _kodDogrulandi ? _sifreAsamasi() : _kodAsamasi()),
            if (_kodDogrulandi) _ozelBilgiKarti(),
            const SizedBox(height: 32),
            const Center(
              child: Text('Kaydettikten sonra ana sayfan açılır.',
                  style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kodAsamasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Hesabını aç',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.koyuYesil)),
        const SizedBox(height: 6),
        const Text('Yöneticinden aldığın kullanıcı numarasını ve geçici kodu gir.',
            style: TextStyle(color: AppColors.griYazi)),
        const SizedBox(height: 20),
        const Text('Kullanıcı numarası', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _no,
          keyboardType: TextInputType.number,
          decoration: kutuStili('Örn. 10427', Icons.badge_outlined),
        ),
        const SizedBox(height: 16),
        const Text('Geçici kod', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _kod,
          keyboardType: TextInputType.number,
          decoration: kutuStili('6 haneli kod', Icons.key_outlined),
        ),
        _hataYazisi(),
        const SizedBox(height: 20),
        _anaButon('Kodu doğrula', _koduDogrula),
      ],
    );
  }

  Widget _sifreAsamasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.check_circle_outline, size: 16, color: AppColors.vurguYesil),
            const SizedBox(width: 4),
            const Expanded(
              child: Text('Geçici kod doğrulandı',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.vurguYesil)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.koyuKrem, borderRadius: BorderRadius.circular(16)),
              child: Text('Kullanıcı no: ${_no.text.trim()}', style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Şifreni oluştur',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.koyuYesil)),
        const SizedBox(height: 6),
        const Text('Bundan sonraki girişlerinde kullanıcı numaran ve bu şifreyi kullanacaksın.',
            style: TextStyle(color: AppColors.griYazi)),
        const SizedBox(height: 20),
        const Text('Yeni şifre', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _sifre,
          obscureText: _sifreGizli,
          decoration: kutuStili('Yeni şifreni gir', Icons.lock_outline).copyWith(
            suffixIcon: gozButonu(_sifreGizli, () => setState(() => _sifreGizli = !_sifreGizli)),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Yeni şifreyi tekrar et', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: _sifreTekrar,
          obscureText: _tekrarGizli,
          decoration: kutuStili('Şifreni doğrula', Icons.verified_user_outlined).copyWith(
            suffixIcon: gozButonu(_tekrarGizli, () => setState(() => _tekrarGizli = !_tekrarGizli)),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.koyuKrem, borderRadius: BorderRadius.circular(14)),
          child: const Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 18, color: AppColors.vurguYesil),
              SizedBox(width: 8),
              Expanded(
                child: Text('Kolay tahmin edilmeyen ve yalnızca senin bildiğin bir şifre seç. En az 6 karakter.',
                    style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
              ),
            ],
          ),
        ),
        _hataYazisi(),
        const SizedBox(height: 20),
        _anaButon('Şifreyi kaydet ve devam et', _sifreyiKaydet, okGoster: true),
      ],
    );
  }

  // Figma'daki turuncu "Şifren sana özeldir" kartı: ana kartın altına hafifçe biner, ters yöne eğiktir
  Widget _ozelBilgiKarti() {
    return Transform.translate(
      offset: const Offset(0, -6),
      child: Transform.rotate(
        angle: 0.014,
        child: Container(
          margin: const EdgeInsets.only(left: 36),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.turuncu, borderRadius: BorderRadius.circular(20)),
          child: const Row(
            children: [
              Icon(Icons.shield_outlined, size: 20, color: AppColors.koyuYesil),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Şifren sana özeldir',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                    SizedBox(height: 4),
                    Text('Yöneticin şifreni göremez; gerektiğinde yalnızca yeni bir geçici kod oluşturabilir.',
                        style: TextStyle(fontSize: 12, color: AppColors.koyuYesil)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hataYazisi() {
    if (_hata == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(_hata!, style: const TextStyle(color: AppColors.uyari)),
    );
  }

  Widget _anaButon(String yazi, VoidCallback islem, {bool okGoster = false}) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _yukleniyor ? null : islem,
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
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(yazi)),
                  if (okGoster) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}