import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/tarama_alani.dart';
import 'package:lab_app/parcalar/urun_ayrintilari.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Boş şişe etiketini okutma sayfası (Figma: "QR / NFC Okut").
// Boş etiketin kodu Ürün Ekle'ye döner; bir ürüne bağlı etikette ürünün bilgileri açılır.
class EtiketOkut extends StatelessWidget {
  const EtiketOkut({super.key});

  void _okundu(BuildContext context, String ham) {
    final kod = etiketKoduCoz(ham);
    if (kod == null) {
      mesajGoster(context, 'Bu QR bir Labby şişe etiketi değil.');
      return;
    }
    // Ürünler gelmeden etiketin boş olup olmadığı bilinemez
    if (!lab.urunlerHazir) {
      mesajGoster(context, 'Envanter henüz yüklenmedi, birazdan tekrar okut.');
      return;
    }
    final u = lab.kodlaBul(kod);
    if (u == null) {
      Navigator.pop(context, kod);
      return;
    }
    altPencere<void>(
      context,
      u.ad,
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Bu etiket zaten bu ürüne bağlı. Yeni ürün için boş bir etiket okut.',
              style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          const SizedBox(height: 8),
          UrunAyrintilari(u),
        ],
      ),
    );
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
            const SayfaBasligi(baslik: 'QR Okut', altBaslik: 'Boş şişe etiketini bağla', geri: true),
            const SizedBox(height: 16),
            Kart(
              ic: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TaramaAlani(
                    baslik: 'QR ile okut',
                    yazi: 'Boş şişe etiketini kareye hizala.',
                    okundu: (ham) => _okundu(context, ham),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(12)),
                    child: const Text(
                      'Kayıtlı bir şişeyi okutursan ürünün bilgileri açılır.',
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
