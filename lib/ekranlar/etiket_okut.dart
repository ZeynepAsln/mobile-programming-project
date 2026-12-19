import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/tarama_alani.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Boş şişe etiketini okutma sayfası (Figma: "QR / NFC Okut").
// Şimdilik yalnızca arayüz: gerçek kamera/NFC yok, okuma alanına dokununca
// QR Üret'in boş etiketlerinden ilki okunmuş gibi Ürün Ekle'ye geri döner.
class EtiketOkut extends StatefulWidget {
  const EtiketOkut({super.key});

  @override
  State<EtiketOkut> createState() => _EtiketOkutState();
}

class _EtiketOkutState extends State<EtiketOkut> {
  bool _qrModu = true; // false = NFC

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
            const SayfaBasligi(baslik: 'QR / NFC Okut', altBaslik: 'Boş şişe etiketini bağla', geri: true),
            const SizedBox(height: 16),
            Kart(
              ic: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TaramaAlani(
                    qrModu: _qrModu,
                    islem: 'okut',
                    nfcBaslik: 'Boş şişe etiketini yaklaştır',
                    nfcAciklama: 'Kod okunduğunda ürün formuna bağlanır.',
                    qrBaslik: 'QR kodunu kareye hizala',
                    qrYazisi: 'Kamera yalnızca boş şişe etiketini okuyacak.',
                    modDegistir: () => setState(() => _qrModu = !_qrModu),
                    okut: () => Navigator.pop(context, lab.bosEtiketler.firstOrNull ?? 'LBY-00427'),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(12)),
                    child: const Text(
                      'İstersen üstteki düğmeyle NFC ve QR arasında geçiş yapabilirsin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.griYazi),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
