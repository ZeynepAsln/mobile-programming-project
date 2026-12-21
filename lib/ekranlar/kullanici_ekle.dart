import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';

class KullaniciEkle extends StatefulWidget {
  const KullaniciEkle({super.key});

  @override
  State<KullaniciEkle> createState() => _KullaniciEkleState();
}

class _KullaniciEkleState extends State<KullaniciEkle> {
  final _formKey = GlobalKey<FormState>();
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

  @override
  void dispose() {
    _ad.dispose();
    _soyad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          ],
        ),
      ),
    );
  }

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
}
