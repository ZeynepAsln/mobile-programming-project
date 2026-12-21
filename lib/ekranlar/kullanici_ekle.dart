import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/kullanicilar.dart';

// Yöneticinin yeni hesap tanımladığı kısa form
class KullaniciEkle extends StatefulWidget {
  const KullaniciEkle({super.key});

  @override
  State<KullaniciEkle> createState() => _KullaniciEkleState();
}

class _KullaniciEkleState extends State<KullaniciEkle> {
  final _formKey = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _soyad = TextEditingController();
  String _rol = 'Öğretmen';
  bool _ikincil = false;

  @override
  void dispose() {
    _ad.dispose();
    _soyad.dispose();
    super.dispose();
  }

    Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    final k = Kullanici(
      no: lab.siradakiNo(_rol),
      ad: _ad.text.trim(),
      soyad: _soyad.text.trim(),
      rol: _rol,
      ikincilYetki: _rol == 'Öğretmen' && _ikincil,
    );
    try {
      final kod = await lab.kullaniciEkle(k); // FIRESTORE: gerçek hesap kaydı
      if (!mounted) return;
      await geciciKoduGoster(context, k, kod);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) mesajGoster(context, 'Kaydedilemedi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          ],
        ),
      ),
    );
  }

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
}
