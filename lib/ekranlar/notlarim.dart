import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/yapilacaklar.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Kişisel notlar ve yapılacaklar. Yapılacaklar Ana Sayfa'daki listeyle aynıdır.
// Figma'da tasarımı yok, genel temaya göre hazırlandı.
class Notlarim extends StatefulWidget {
  const Notlarim({super.key});

  @override
  State<Notlarim> createState() => _NotlarimState();
}

class _NotlarimState extends State<Notlarim> {
  int _bolum = 0; // 0: Notlar, 1: Yapılacaklar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 3),
      body: ListenableBuilder(
        listenable: lab,
        builder: (context, _) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            SayfaBasligi(
              baslik: 'Notlarım',
              altBaslik: 'Yalnızca sana özel',
              geri: true,
              sag: IconButton(
                onPressed: () => _bolum == 0 ? _notYaz(null) : yapilacakEkle(context),
                tooltip: _bolum == 0 ? 'Not ekle' : 'Yapılacak ekle',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.turuncu,
                  fixedSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.add, color: AppColors.koyuYesil),
              ),
            ),
            const SizedBox(height: 16),
            SegmentSecici(
              secenekler: const ['Notlar', 'Yapılacaklar'],
              secili: _bolum,
              sec: (i) => setState(() => _bolum = i),
            ),
            const SizedBox(height: 14),
            if (_bolum == 0) ...[
              for (final n in lab.notlar) _notKarti(n),
              if (lab.notlar.isEmpty)
                const BosBilgi(Icons.edit_note, 'Henüz notun yok. + ile ekleyebilirsin.'),
            ] else
              const Kart(ic: EdgeInsets.fromLTRB(4, 6, 6, 6), child: YapilacakListesi()),
          ],
        ),
      ),
    );
  }

  // Kareli defter kâğıdı görünümünde not; dokununca düzenlenir
  Widget _notKarti(Not n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _notYaz(n),
          child: CustomPaint(
            painter: KareliKagit(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.baslik,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                      ),
                      IconButton(
                        onPressed: () => _sil(n),
                        tooltip: 'Notu sil',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.griYazi),
                      ),
                    ],
                  ),
                  if (n.metin.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 8),
                      child: Text(n.metin, style: const TextStyle(fontSize: 14, color: AppColors.koyuYesil)),
                    ),
                  Text(gunYaz(n.tarih), style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _sil(Not n) {
    final yer = lab.notlar.indexOf(n);
    lab.notlar.remove(n);
    lab.degisti();
    mesajGoster(context, 'Not silindi.', eylem: 'Geri al', dokun: () {
      lab.notlar.insert(yer.clamp(0, lab.notlar.length), n);
      lab.degisti();
    });
  }

  // Yeni not (n == null) veya var olanı düzenleme
  Future<void> _notYaz(Not? n) async {
    final baslik = TextEditingController(text: n?.baslik);
    final metin = TextEditingController(text: n?.metin);
    final kaydet = await altPencere<bool>(
      context,
      n == null ? 'Yeni not' : 'Notu düzenle',
      (context) => ListenableBuilder(
        listenable: baslik,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: baslik,
              autofocus: n == null,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: girdiStili('Başlık').copyWith(counterText: ''),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: metin,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: girdiStili('Notunu yaz...'),
            ),
            const SizedBox(height: 14),
            AnaButon('Kaydet',
                ikon: Icons.check,
                dokun: baslik.text.trim().isEmpty ? null : () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );
    if (kaydet != true) return;
    if (n == null) {
      lab.notlar.insert(0, Not(baslik.text.trim(), metin.text.trim(), DateTime.now()));
    } else {
      n.baslik = baslik.text.trim();
      n.metin = metin.text.trim();
      n.tarih = DateTime.now();
    }
    lab.degisti();
  }
}

// Kareli defter zemini (Notlarım kartı ve notlar)
class KareliKagit extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final kalem = Paint()
      ..color = AppColors.girdiZemin
      ..strokeWidth = 1;
    const aralik = 18.0;
    for (var x = aralik; x < size.width; x += aralik) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), kalem);
    }
    for (var y = aralik; y < size.height; y += aralik) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), kalem);
    }
  }

  @override
  bool shouldRepaint(KareliKagit oldDelegate) => false;
}
