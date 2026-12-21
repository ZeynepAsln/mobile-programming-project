import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_ayrinti.dart';
import 'package:lab_app/ekranlar/deney_bilgileri.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';
import 'package:lab_app/ekranlar/yonetici_onayi.dart';

// O gün deney veya plan var mı? (takvimdeki nokta)
bool gunDolu(DateTime gun) =>
    lab.deneyler.any((d) => ayniGun(d.baslangic, gun)) || lab.planlar.any((p) => ayniGun(p.zaman, gun));

// Aylık takvim ve seçilen günün deneyleri / planları.
// Figma'da tasarımı yok, genel temaya göre hazırlandı.
class Takvim extends StatefulWidget {
  final DateTime? gun; // Ana Sayfa'da dokunulan gün
  const Takvim({super.key, this.gun});

  @override
  State<Takvim> createState() => _TakvimState();
}

class _TakvimState extends State<Takvim> {
  late DateTime _secili = widget.gun ?? _bugun;
  late DateTime _ay = DateTime(_secili.year, _secili.month); // görünen ay

  DateTime get _bugun {
    final t = DateTime.now();
    return DateTime(t.year, t.month, t.day);
  }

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
              baslik: 'Takvim',
              altBaslik: 'Deneylerin ve planların',
              geri: true,
              sag: ayniGun(_secili, _bugun) && _ay.month == _bugun.month && _ay.year == _bugun.year
                  ? null
                  : TextButton(
                      onPressed: () => setState(() {
                        _secili = _bugun;
                        _ay = DateTime(_bugun.year, _bugun.month);
                      }),
                      style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
                      child: const Text('Bugün'),
                    ),
            ),
            const SizedBox(height: 16),
            _ayKarti(),
            const SizedBox(height: 18),
            _gunBasligi(),
            const SizedBox(height: 10),
            ..._gununIcerigi(),
          ],
        ),
      ),
    );
  }

  void _ayDegistir(int fark) => setState(() => _ay = DateTime(_ay.year, _ay.month + fark));

  Widget _ayKarti() {
    final bosluk = _ay.weekday - 1; // ayın ilk gününden önceki boş kutular
    final gunSayisi = DateTime(_ay.year, _ay.month + 1, 0).day;
    Widget ok(IconData ikon, String aciklama, int fark) => IconButton(
          onPressed: () => _ayDegistir(fark),
          tooltip: aciklama,
          icon: Icon(ikon, color: AppColors.vurguYesil),
        );
    return Kart(
      ic: const EdgeInsets.fromLTRB(10, 4, 10, 12),
      child: Column(
        children: [
          Row(
            children: [
              ok(Icons.chevron_left, 'Önceki ay', -1),
              Expanded(
                child: Text('${aylar[_ay.month - 1]} ${_ay.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              ),
              ok(Icons.chevron_right, 'Sonraki ay', 1),
            ],
          ),
          Row(
            children: [
              for (final g in kisaGunler)
                Expanded(
                  child: Text(g,
                      textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.griYazi)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var hafta = 0; hafta * 7 < bosluk + gunSayisi; hafta++)
            Row(
              children: [
                for (var sutun = 0; sutun < 7; sutun++)
                  Expanded(child: _gunKutusu(hafta * 7 + sutun - bosluk + 1, gunSayisi)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _gunKutusu(int no, int gunSayisi) {
    if (no < 1 || no > gunSayisi) return const SizedBox(height: 46);
    final gun = DateTime(_ay.year, _ay.month, no);
    final secili = ayniGun(gun, _secili);
    final bugun = ayniGun(gun, _bugun);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: secili ? AppColors.turuncu : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: bugun && !secili ? const BorderSide(color: AppColors.turuncu) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _secili = gun),
          child: SizedBox(
            height: 42,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$no',
                    style:
                        const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                const SizedBox(height: 3),
                GunNoktasi(gorunur: gunDolu(gun), koyu: secili),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gunBasligi() {
    return Row(
      children: [
        Expanded(
          child: Text('${tarihYaz(_secili, yil: false)} ${gunler[_secili.weekday - 1]}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
        ),
        if (!_secili.isBefore(_bugun)) // geçmişe plan yapılmaz
          TextButton.icon(
            onPressed: _planEkle,
            style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Plan ekle'),
          ),
      ],
    );
  }

  List<Widget> _gununIcerigi() {
    final deneyler = lab.deneyler.where((d) => ayniGun(d.baslangic, _secili)).toList()
      ..sort((a, b) => a.baslangic.compareTo(b.baslangic));
    final planlar = lab.planlar.where((p) => ayniGun(p.zaman, _secili)).toList()
      ..sort((a, b) => a.zaman.compareTo(b.zaman));
    if (deneyler.isEmpty && planlar.isEmpty) {
      return const [BosBilgi(Icons.event_available_outlined, 'Bu gün için deney veya plan yok.')];
    }
    return [
      for (final d in deneyler) _deneySatiri(d),
      for (final p in planlar) _planSatiri(p),
    ];
  }

  Widget _deneySatiri(Deney d) {
    final (rozet, sayfa) = switch (d.durum) {
      DeneyDurumu.aktif => (const Rozet('Devam ediyor'), DeneyBilgileri(d)),
      DeneyDurumu.onayBekliyor => (
          const Rozet('Onay bekliyor', renk: AppColors.uyari, zemin: AppColors.seftali),
          YoneticiOnayi(d),
        ),
      DeneyDurumu.tamamlandi => (
          d.basarili == true
              ? const Rozet('Başarılı', ikon: Icons.check)
              : const Rozet('Başarısız', ikon: Icons.close, renk: AppColors.uyari, zemin: AppColors.seftali),
          DeneyAyrinti(deney: d),
        ),
    };
    return _satir(
      saat: d.baslangic,
      baslik: d.ad,
      altYazi: '${d.malzemeler.length} kimyasal',
      sag: rozet,
      dokun: () => sayfaAc(context, sayfa),
    );
  }

  Widget _planSatiri(Plan p) {
    return _satir(
      saat: p.zaman,
      baslik: p.baslik,
      altYazi: 'Plan · hazırlamak için dokun',
      sag: IconButton(
        onPressed: () {
          lab.planlar.remove(p);
          lab.degisti();
        },
        tooltip: 'Planı sil',
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.griYazi),
      ),
      dokun: () => sayfaAc(context, DeneyEkle(deneyAdi: p.baslik)),
    );
  }

  Widget _satir({
    required DateTime saat,
    required String baslik,
    required String altYazi,
    required Widget sag,
    required VoidCallback dokun,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Kart(
        ic: const EdgeInsets.all(12),
        dokun: dokun,
        child: Row(
          children: [
            Text(saatYaz(saat),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.vurguYesil)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(baslik, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  Text(altYazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            sag,
          ],
        ),
      ),
    );
  }

  Future<void> _planEkle() async {
    final ad = TextEditingController();
    var saat = const TimeOfDay(hour: 10, minute: 30);
    final kaydet = await altPencere<bool>(
      context,
      'Plan ekle',
      (context) => StatefulBuilder(
        builder: (context, yenile) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${tarihYaz(_secili)} ${gunler[_secili.weekday - 1]}',
                style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
            const SizedBox(height: 12),
            const AlanEtiketi('Deney adı'),
            const SizedBox(height: 4),
            TextField(
              controller: ad,
              maxLength: 60,
              onChanged: (_) => yenile(() {}),
              textCapitalization: TextCapitalization.words,
              decoration: girdiStili('Örn. Asit–Baz Titrasyonu').copyWith(counterText: ''),
            ),
            const SizedBox(height: 8),
            // Kütüphanedeki deneyler tek dokunuşla seçilir
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final h in lab.hazirDeneyler)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => yenile(() => ad.text = h.ad),
                    child: ad.text == h.ad
                        ? Rozet(h.ad, ikon: Icons.check)
                        : Rozet(h.ad, renk: AppColors.griYazi, zemin: AppColors.girdiZemin),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const AlanEtiketi('Saat'),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () async {
                final secilen = await showTimePicker(
                  context: context,
                  initialTime: saat,
                  helpText: 'Saat seç',
                  cancelText: 'Vazgeç',
                  confirmText: 'Tamam',
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                    child: child!,
                  ),
                );
                if (secilen != null) yenile(() => saat = secilen);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.girdiZemin,
                foregroundColor: AppColors.koyuYesil,
                alignment: Alignment.centerLeft,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: AppColors.kenar),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.schedule, size: 18),
              label: Text(saatYaz(DateTime(0, 1, 1, saat.hour, saat.minute))),
            ),
            const SizedBox(height: 14),
            AnaButon('Kaydet',
                ikon: Icons.check, dokun: ad.text.trim().isEmpty ? null : () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );
    if (kaydet != true) return;
    lab.planlar.add(Plan(
      ad.text.trim(),
      DateTime(_secili.year, _secili.month, _secili.day, saat.hour, saat.minute),
    ));
    lab.degisti();
  }
}

// Günün altındaki küçük nokta: o gün deney veya plan var
class GunNoktasi extends StatelessWidget {
  final bool gorunur;
  final bool koyu;
  const GunNoktasi({super.key, required this.gorunur, required this.koyu});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: !gorunur ? Colors.transparent : (koyu ? AppColors.koyuYesil : AppColors.vurguYesil),
      ),
    );
  }
}
