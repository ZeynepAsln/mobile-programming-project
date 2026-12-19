import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/sise_okutma.dart';
import 'package:lab_app/parcalar/tarama_alani.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Devam eden deneye sonradan şişe ekleme
class MalzemeEkle extends StatefulWidget {
  final Deney deney;
  const MalzemeEkle(this.deney, {super.key});

  @override
  State<MalzemeEkle> createState() => _MalzemeEkleState();
}

class _MalzemeEkleState extends State<MalzemeEkle> {
  bool _qrModu = true;
  bool _araniyor = false;

  Deney get _deney => widget.deney;

  Set<String> get _idler => {
        for (final m in _deney.malzemeler) lab.malzemeninUrunu(m)?.id ?? m.urunId,
      };

  Future<void> _okut() async {
    setState(() => _araniyor = true);
    final u = await siseOkut(_idler);
    if (!mounted) return;
    setState(() => _araniyor = false);
    if (!urunUygunMu(context, u, _idler)) return;
    setState(() => _deney.malzemeler.add(DeneyMalzemesi.urunden(u!)));
    lab.logEkle('Deney', '${u!.ad}, "${_deney.ad}" deneyine eklendi.');
    mesajGoster(context, '${u.ad} deneye eklendi.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SayfaBasligi(baslik: 'Malzeme Ekle', altBaslik: 'Aktif deneyine malzeme ekle', geri: true),
            const SizedBox(height: 16),
            Kart(
              ic: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.science_outlined, size: 18, color: AppColors.vurguYesil),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_deney.ad,
                        style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  ),
                  const Rozet('Aktif'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Kart(
              ic: const EdgeInsets.fromLTRB(12, 12, 12, 20),
              child: TaramaAlani(
                qrModu: _qrModu,
                islem: 'malzeme ekle',
                nfcBaslik: 'Şişeyi telefonun arkasına yaklaştır',
                nfcAciklama: 'Okutulan ürün aşağıdaki listeye eklenir.',
                qrYazisi: 'Kamerayı ürünün QR koduna tut.',
                araniyor: _araniyor,
                modDegistir: () => setState(() => _qrModu = !_qrModu),
                okut: _okut,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text('Deneydeki malzemeler',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                ),
                Text('${_deney.malzemeler.length} malzeme',
                    style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
              ],
            ),
            const SizedBox(height: 10),
            for (final m in _deney.malzemeler)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Kart(
                  ic: const EdgeInsets.fromLTRB(10, 8, 18, 8),
                  child: Row(
                    children: [
                      KimyasalIkonu(m.tehlike),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.ad,
                                style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                            if (m.qrKod.isNotEmpty)
                              Text(m.qrKod, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle_outline, size: 20, color: AppColors.vurguYesil),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_user_outlined, size: 16, color: AppColors.vurguYesil),
                SizedBox(width: 6),
                Text('Girdiğin miktarlar ve notların korunur.',
                    style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
              ],
            ),
            const SizedBox(height: 14),
            AnaButon('Deneye dön', ikon: Icons.arrow_forward, dokun: () => Navigator.pop(context)),
            const SizedBox(height: 10),
            const Text('Yeni malzemeler mevcut deneye eklenir.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
          ],
        ),
      ),
    );
  }
}
