import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_ayrinti.dart';

// Deney kütüphanesi: hazır deneyler ve öğretmenin geçmiş deneyleri
class Deneyler extends StatefulWidget {
  const Deneyler({super.key});

  @override
  State<Deneyler> createState() => _DeneylerState();
}

class _DeneylerState extends State<Deneyler> {
  String _arama = '';
  bool _filtreAcik = false;

  // Filtreler
  String? _sinif;
  final Set<String> _malzemeler = {};
  int _sonuc = 0; // 0: Tümü, 1: Başarılı, 2: Başarısız
  int _deneme = 0; // 0: Tümü, 1: Denendi, 2: Denenmedi

  bool get _filtreVar => _sinif != null || _malzemeler.isNotEmpty || _sonuc != 0 || _deneme != 0;

  void _temizle() {
    setState(() {
      _sinif = null;
      _malzemeler.clear();
      _sonuc = 0;
      _deneme = 0;
    });
  }

  bool _uyuyor(_Satir s) {
    final yazilar = [s.ad, ...s.malzemeler];
    return yazilar.any((y) => aramaMetni(y).contains(_arama)) &&
        (_sinif == null || s.sinif == _sinif) &&
        _malzemeler.every(s.malzemeler.contains) &&
        (_sonuc == 0 || s.basarili == (_sonuc == 1)) &&
        (_deneme == 0 || (s.basarili != null) == (_deneme == 1));
  }

  // Hazır ve geçmiş deneyler aynı kart tasarımını kullanır
  List<_Satir> _satirlar(bool gecmis) {
    if (gecmis) {
      return [
        for (final d in lab.gecmis)
          _Satir(
            ad: d.ad,
            sure: '${d.sureDk} dk',
            sinif: d.sinif ?? '',
            puan: d.puan,
            puanYazisi: gunYaz(d.baslangic),
            eksik: lab.eksikSayisi(d.malzemeler),
            basarili: d.basarili,
            malzemeler: [
              for (final m in d.malzemeler) m.ad,
              ...?lab.hazirBul(d.ad)?.gerecler,
            ],
            ayrinti: DeneyAyrinti(deney: d),
          ),
      ];
    }
    return [
      for (final h in lab.hazirDeneyler)
        _Satir(
          ad: h.ad,
          sure: 'Ort. ${h.ortSure} dk',
          sinif: h.sinif,
          puan: h.puan.round(),
          puanYazisi: '(${h.degerlendirme})',
          eksik: lab.eksikSayisi(h.malzemeler),
          basarili: lab.sonDeneme(h.ad)?.basarili,
          malzemeler: [for (final m in h.malzemeler) m.ad, ...h.gerecler],
          ayrinti: DeneyAyrinti(hazir: h),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([lab, gecmisiGoster]),
      builder: (context, _) {
        final gecmis = gecmisiGoster.value;
        final tumu = _satirlar(gecmis);
        final liste = tumu.where(_uyuyor).toList();
        final daraltilmis = _filtreVar || _arama.isNotEmpty;

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            SayfaBasligi(
              baslik: 'Deneyler',
              altBaslik: 'Deney kütüphanen',
              sag: Rozet('${tumu.length} deney', ikon: Icons.menu_book_outlined),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AramaKutusu(
                    ipucu: 'Deney adı veya malzeme ara',
                    degisti: (v) => setState(() => _arama = aramaMetni(v)),
                  ),
                ),
                const SizedBox(width: 10),
                _filtreButonu(),
              ],
            ),
            if (_filtreAcik) ...[
              const SizedBox(height: 14),
              _filtrePaneli(tumu, liste.length),
            ],
            const SizedBox(height: 14),
            SegmentSecici(
              secenekler: const ['Hazır deneyler', 'Geçmiş deneylerim'],
              secili: gecmis ? 1 : 0,
              sec: (i) => gecmisiGoster.value = i == 1,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                      gecmis ? 'Denediğin deneyler ve son sonuçların.' : 'Bir deney seç, malzemelerini kontrol et.',
                      style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ),
                const SizedBox(width: 8),
                Text('${liste.length} ${daraltilmis ? 'sonuç' : (gecmis ? 'kayıt' : 'deney')}',
                    style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
              ],
            ),
            if (_filtreVar) ...[const SizedBox(height: 10), _seciliFiltreler()],
            const SizedBox(height: 12),
            for (final s in liste) _deneyKarti(s),
            if (liste.isEmpty)
              BosBilgi(Icons.search_off, daraltilmis ? 'Aramana uygun deney bulunamadı.' : 'Henüz deney yok.'),
          ],
        );
      },
    );
  }

  // Filtre açıkken koyu; seçili filtre varsa turuncu nokta
  Widget _filtreButonu() {
    return Badge(
      isLabelVisible: _filtreVar,
      backgroundColor: AppColors.turuncu,
      smallSize: 14,
      child: IconButton(
        onPressed: () => setState(() => _filtreAcik = !_filtreAcik),
        tooltip: 'Filtrele',
        style: IconButton.styleFrom(
          backgroundColor: _filtreAcik ? AppColors.koyuYesil : Colors.white,
          fixedSize: const Size(52, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: Icon(Icons.tune, size: 20, color: _filtreAcik ? Colors.white : AppColors.vurguYesil),
      ),
    );
  }

  Widget _filtrePaneli(List<_Satir> tumu, int adet) {
    final secilebilir = {for (final s in tumu) ...s.malzemeler}.difference(_malzemeler).toList()
      ..sort((a, b) => aramaMetni(a).compareTo(aramaMetni(b)));
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Filtreler',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              ),
              TextButton(
                onPressed: _filtreVar ? _temizle : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
                child: const Text('Temizle'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AcilirSecici<String?>(
                  etiket: 'Sınıf',
                  deger: _sinif,
                  secenekler: {null: 'Tümü', for (final s in siniflar) s: s},
                  sec: (v) => setState(() => _sinif = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AcilirSecici<String>(
                  // key: her seçimden sonra liste yeniden "Malzeme seç" ile başlasın
                  key: ValueKey(_malzemeler.length),
                  etiket: 'Malzemeler',
                  deger: null,
                  ipucu: 'Malzeme seç',
                  secenekler: {for (final m in secilebilir) m: m},
                  sec: (v) => setState(() => _malzemeler.add(v!)),
                ),
              ),
            ],
          ),
          if (_malzemeler.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in _malzemeler)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _malzemeler.remove(m)),
                    child: Rozet(m, ikon: Icons.check),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const AlanEtiketi('Deney sonucu'),
          const SizedBox(height: 4),
          SegmentSecici(
            yukseklik: 32,
            secenekler: const ['Tümü', 'Başarılı', 'Başarısız'],
            secili: _sonuc,
            sec: (i) => setState(() => _sonuc = i),
          ),
          const SizedBox(height: 12),
          const AlanEtiketi('Deneme durumu'),
          const SizedBox(height: 4),
          SegmentSecici(
            yukseklik: 32,
            secenekler: const ['Tümü', 'Denendi', 'Denenmedi'],
            secili: _deneme,
            sec: (i) => setState(() => _deneme = i),
          ),
          const SizedBox(height: 14),
          AnaButon('$adet deneyi göster', dokun: () => setState(() => _filtreAcik = false)),
        ],
      ),
    );
  }

  // Listenin üstündeki seçili filtreler; dokununca kalkar
  Widget _seciliFiltreler() {
    Widget cip(String yazi, VoidCallback kaldir) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(kaldir),
          child: Rozet(yazi, ikon: Icons.close, renk: AppColors.griYazi, zemin: AppColors.girdiZemin),
        );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (_sinif != null) cip(_sinif!, () => _sinif = null),
        for (final m in _malzemeler) cip(m, () => _malzemeler.remove(m)),
        if (_sonuc != 0) cip(_sonuc == 1 ? 'Başarılı' : 'Başarısız', () => _sonuc = 0),
        if (_deneme != 0) cip(_deneme == 1 ? 'Denendi' : 'Denenmedi', () => _deneme = 0),
      ],
    );
  }

  Widget _deneyKarti(_Satir s) {
    final (ikon, yazi, renk) = switch (s.basarili) {
      true => (Icons.check_circle_outline, 'Son deneme: Başarılı', AppColors.vurguYesil),
      false => (Icons.close, 'Son deneme: Başarısız', AppColors.uyari),
      null => (Icons.science_outlined, 'Henüz denemedin', AppColors.griYazi),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Kart(
        dokun: () => sayfaAc(context, s.ayrinti),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(s.ad,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                ),
                const SizedBox(width: 8),
                s.eksik == 0
                    ? const Rozet('Stok hazır', ikon: Icons.check)
                    : Rozet('${s.eksik} eksik',
                        ikon: Icons.warning_amber_rounded, renk: AppColors.uyari, zemin: AppColors.seftali),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.schedule, size: 15, color: AppColors.griYazi),
                const SizedBox(width: 6),
                Text(s.sure, style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
                Container(
                    width: 1, height: 12, margin: const EdgeInsets.symmetric(horizontal: 16), color: AppColors.kenar),
                const Icon(Icons.menu_book_outlined, size: 15, color: AppColors.griYazi),
                const SizedBox(width: 6),
                Text(s.sinif, style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Yildizlar(s.puan),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.puanYazisi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ),
                s.basarili == null
                    ? const Rozet('Denenmedi', renk: AppColors.griYazi, zemin: AppColors.girdiZemin)
                    : const Rozet('Denendi'),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.kenar),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(ikon, size: 16, color: renk),
                const SizedBox(width: 6),
                Expanded(child: Text(yazi, style: TextStyle(fontSize: 13, color: renk))),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.griYazi),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Satir {
  final String ad;
  final String sure;
  final String sinif;
  final int puan;
  final String puanYazisi;
  final int eksik; // stokta olmayan malzeme sayısı
  final bool? basarili; // null = hiç denenmedi
  final List<String> malzemeler;
  final Widget ayrinti;

  _Satir({
    required this.ad,
    required this.sure,
    required this.sinif,
    required this.puan,
    required this.puanYazisi,
    required this.eksik,
    required this.basarili,
    required this.malzemeler,
    required this.ayrinti,
  });
}
