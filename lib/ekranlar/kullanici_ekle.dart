import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
<<<<<<< HEAD
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';

=======
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/kullanicilar.dart';

// Yöneticinin yeni hesap tanımladığı kısa form
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
class KullaniciEkle extends StatefulWidget {
  const KullaniciEkle({super.key});

  @override
  State<KullaniciEkle> createState() => _KullaniciEkleState();
}

class _KullaniciEkleState extends State<KullaniciEkle> {
  final _formKey = GlobalKey<FormState>();
<<<<<<< HEAD
  final _servis = KullaniciServisi();
  final _ad = TextEditingController();
  final _soyad = TextEditingController();
  String _rol = 'Öğrenci';
  bool _ikincilYonetici = false;
  String? _no; // atanacak numara, Firestore'dan gelince dolar
  bool _kaydediliyor = false;

  static const _roller = ['Öğrenci', 'Öğretmen', 'Yönetici'];

  @override
  void initState() {
    super.initState();
    _numarayiGetir();
  }

  Future<void> _numarayiGetir() async {
    final no = await _servis.siradakiNo();
    if (mounted) setState(() => _no = no);
  }
=======
  final _ad = TextEditingController();
  final _soyad = TextEditingController();
  String _rol = 'Öğretmen';
  bool _ikincil = false;
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9

  @override
  void dispose() {
    _ad.dispose();
    _soyad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
<<<<<<< HEAD
    if (!_formKey.currentState!.validate() || _no == null) return;
    setState(() => _kaydediliyor = true);
    try {
      final kod = await _servis.kullaniciEkle(
        no: _no!,
        ad: _ad.text.trim(),
        soyad: _soyad.text.trim(),
        rol: _rol,
        ikincilYonetici: _ikincilYonetici,
      );
      if (!mounted) return;
      await _sonucuGoster(_no!, kod);
      if (mounted) Navigator.pop(context); // Araçlarım'a dön
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kaydedilemedi: $e')));
      _numarayiGetir(); // numara alındıysa yenisini getir
    }
  }

  // Kayıttan sonra numarayı ve geçici kodu gösteren pencere
  Future<void> _sonucuGoster(String no, String kod) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Kullanıcı eklendi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_ad.text.trim()} ${_soyad.text.trim()} · $_rol'),
            const SizedBox(height: 16),
            _bilgiSatiri('Kullanıcı no', no),
            const SizedBox(height: 8),
            _bilgiSatiri('Geçici kod', kod),
            const SizedBox(height: 16),
            const Text(
              'Bu bilgileri kullanıcıya ilet. İlk girişte "İlk kez mi giriyorsun?" ekranından kendi şifresini oluşturacak.',
              style: TextStyle(fontSize: 12, color: AppColors.griYazi),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(backgroundColor: AppColors.koyuYesil),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
=======
    if (!_formKey.currentState!.validate()) return;
    final k = Kullanici(
      no: lab.siradakiNo(_rol),
      ad: _ad.text.trim(),
      soyad: _soyad.text.trim(),
      rol: _rol,
      ikincilYetki: _rol == 'Öğretmen' && _ikincil,
    );
    final kod = lab.geciciKodUret();
    lab.kullanicilar.add(k);
    lab.logEkle('Kullanıcı', '${k.tamAd} (${k.no}) hesabı oluşturuldu.');
    await geciciKoduGoster(context, k, kod);
    if (mounted) Navigator.pop(context);
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
<<<<<<< HEAD
      appBar: AppBar(backgroundColor: AppColors.arkaPlan, title: const Text('Kullanıcı Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Yeni hesabı tanımla', style: TextStyle(color: AppColors.griYazi)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kullanıcı bilgileri',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                  const SizedBox(height: 4),
                  const Text('Kullanıcı ilk girişinde kendi şifresini belirleyecek.',
                      style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _alan(
                          'İsim',
                          TextFormField(
                            controller: _ad,
                            decoration: kutuStili('İsim', Icons.person_outline),
                            validator: _zorunlu,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _alan(
                          'Soyisim',
                          TextFormField(
                            controller: _soyad,
                            decoration: kutuStili('Soyisim', Icons.person_outline),
                            validator: _zorunlu,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _alan(
                    'Rol',
                    DropdownButtonFormField<String>(
                      initialValue: _rol,
                      isExpanded: true,
                      decoration: kutuStili('Rol seç', Icons.badge_outlined),
                      items: [
                        for (final r in _roller) DropdownMenuItem(value: r, child: Text(r)),
                      ],
                      onChanged: (v) => setState(() => _rol = v ?? 'Öğrenci'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: AppColors.naneYesili,
                    borderRadius: BorderRadius.circular(14),
                    child: CheckboxListTile(
                      value: _ikincilYonetici,
                      onChanged: (v) => setState(() => _ikincilYonetici = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.koyuYesil,
                      title: const Text('İkincil yönetici yetkisi',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Onay başka bir yetkiliye aktarılırsa işlem yapabilir.',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.arkaPlan, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Atanacak kullanıcı numarası',
                              style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
                        ),
                        Text(_no ?? '...',
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _kaydediliyor || _no == null ? null : _kaydet,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.koyuYesil,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.person_add_alt),
              label: Text(_kaydediliyor ? 'Kaydediliyor...' : 'Kaydet'),
            ),
=======
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 3),
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            const SayfaBasligi(baslik: 'Kullanıcı Ekle', altBaslik: 'Yeni hesabı tanımla', geri: true),
            const SizedBox(height: 16),
            Kart(
              ic: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Kullanıcı bilgileri',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                    const SizedBox(height: 2),
                    const Text('Kullanıcı ilk girişinde kendi şifresini belirleyecek.',
                        style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _alan('İsim', _ad)),
                        const SizedBox(width: 10),
                        Expanded(child: _alan('Soyisim', _soyad)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AcilirSecici<String>(
                      etiket: 'Rol',
                      deger: _rol,
                      zemin: Colors.white,
                      secenekler: const {'Öğretmen': 'Öğretmen', 'Yönetici': 'Yönetici'},
                      sec: (v) => setState(() => _rol = v!),
                    ),
                    const SizedBox(height: 12),
                    IkincilYetkiKutusu(
                      deger: _rol == 'Öğretmen' && _ikincil,
                      degisti: _rol == 'Yönetici' ? null : (v) => setState(() => _ikincil = v),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text('Atanacak kullanıcı numarası',
                                style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                          ),
                          Text(lab.siradakiNo(_rol),
                              style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.vurguYesil)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnaButon('Kaydet', ikon: Icons.person_add_alt, dokun: _kaydet),
                  ],
                ),
              ),
            ),
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
          ],
        ),
      ),
    );
  }

<<<<<<< HEAD
  // ---- Küçük yardımcılar ----

  Widget _alan(String etiket, Widget alan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiket, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        const SizedBox(height: 4),
        alan,
      ],
    );
  }

  Widget _bilgiSatiri(String etiket, String deger) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.arkaPlan, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: Text(etiket, style: const TextStyle(color: AppColors.griYazi))),
          SelectableText(deger,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2, color: AppColors.koyuYesil)),
        ],
      ),
    );
  }

  String? _zorunlu(String? v) => (v == null || v.trim().isEmpty) ? 'Zorunlu' : null;
=======
  Widget _alan(String etiket, TextEditingController kontrol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlanEtiketi(etiket),
        const SizedBox(height: 4),
        TextFormField(
          controller: kontrol,
          textCapitalization: TextCapitalization.words,
          validator: (v) => v!.trim().isEmpty ? 'Zorunlu' : null,
          decoration: girdiStili(etiket, zemin: Colors.white),
        ),
      ],
    );
  }
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
}
