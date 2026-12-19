import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';

// Kütüphanedeki hazır deneyin (hazir) veya geçmiş bir deneyin (deney) ayrıntısı.
// Figma'da tasarımı yok, genel temaya göre hazırlandı.
class DeneyAyrinti extends StatelessWidget {
  final HazirDeney? hazir;
  final Deney? deney;
  const DeneyAyrinti({super.key, this.hazir, this.deney}) : assert((hazir == null) != (deney == null));

  @override
  Widget build(BuildContext context) {
    final ad = hazir?.ad ?? deney!.ad;
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 2),
      body: ListenableBuilder(
        listenable: lab,
        builder: (context, _) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            SayfaBasligi(
              baslik: 'Deney Ayrıntısı',
              altBaslik: hazir != null ? 'Hazır deney' : 'Geçmiş deneyin',
              geri: true,
            ),
            const SizedBox(height: 16),
            _ozet(ad),
            const SizedBox(height: 12),
            _malzemeler(),
            if (hazir != null) ...[
              const SizedBox(height: 12),
              _bolum('Gereçler', [
                Wrap(spacing: 6, runSpacing: 6, children: [for (final g in hazir!.gerecler) Rozet(g)]),
              ]),
            ],
            if (deney != null && deney!.not.isNotEmpty) ...[
              const SizedBox(height: 12),
              _bolum('Deney notu', [Text(deney!.not, style: const TextStyle(color: AppColors.koyuYesil))]),
            ],
            const SizedBox(height: 18),
            AnaButon(
              hazir != null ? 'Bu deneyi hazırla' : 'Yeniden dene',
              ikon: Icons.arrow_forward,
              dokun: () => sayfaAc(context, DeneyEkle(deneyAdi: ad)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ozet(String ad) {
    final d = deney;
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ad, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          if (hazir != null) ...[
            const SizedBox(height: 6),
            Text(hazir!.aciklama, style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Yildizlar(hazir?.puan.round() ?? d!.puan),
              const SizedBox(width: 8),
              Text(
                  hazir != null
                      ? '${hazir!.puan.toStringAsFixed(1).replaceAll('.', ',')} (${hazir!.degerlendirme})'
                      : '${d!.puan} / 5',
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (d != null)
                d.basarili == true
                    ? const Rozet('Başarılı', ikon: Icons.check_circle_outline)
                    : const Rozet('Başarısız', ikon: Icons.close, renk: AppColors.uyari, zemin: AppColors.seftali),
              _bilgi(Icons.menu_book_outlined, hazir?.sinif ?? d!.sinif ?? ''),
              _bilgi(Icons.schedule, hazir != null ? 'Ort. ${hazir!.ortSure} dk' : '${d!.sureDk} dk'),
              if (d != null)
                _bilgi(Icons.calendar_today_outlined, '${gunYaz(d.baslangic)}, ${saatYaz(d.baslangic)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bilgi(IconData ikon, String yazi) =>
      Rozet(yazi, ikon: ikon, renk: AppColors.griYazi, zemin: AppColors.girdiZemin);

  // Her malzemenin miktarı ve şu anki stok durumu
  Widget _malzemeler() {
    final liste = hazir?.malzemeler ?? deney!.malzemeler;
    return _bolum('Malzemeler', [
      for (final m in liste)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              KimyasalIkonu(m.tehlike, boyut: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.ad, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                    Text(m.miktarYazisi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  ],
                ),
              ),
              _stokRozeti(m),
            ],
          ),
        ),
    ]);
  }

  Widget _stokRozeti(DeneyMalzemesi m) {
    final u = lab.stoktaBul(m);
    if (u == null) {
      return const Rozet('Eksik', ikon: Icons.warning_amber_rounded, renk: AppColors.uyari, zemin: AppColors.seftali);
    }
    if (u.depoda) {
      return const Rozet('Depoda', ikon: Icons.lock_outline, renk: AppColors.griYazi, zemin: AppColors.girdiZemin);
    }
    return const Rozet('Hazır', ikon: Icons.check);
  }

  Widget _bolum(String baslik, List<Widget> icerik) {
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(baslik,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 10),
          ...icerik,
        ],
      ),
    );
  }
}
