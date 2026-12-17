import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/servisler/urun_servisi.dart';
import 'package:lab_app/ekranlar/hazirlaniyor.dart';

class AnaSayfa extends StatefulWidget {
  // Alt menüdeki bir sekmeyi açar (1: Envanter, 2: Deneyler, 3: Araçlarım)
  final void Function(int index) sekmeyeGit;
  const AnaSayfa({super.key, required this.sekmeyeGit});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  String _ad = kDebugMode ? ornekKullanici['ad']! : '';

  // Sahte veriler (deneyler ve yapılacaklar sonra Firebase'den gelecek)
  final List<Yapilacak> _yapilacaklar = [
    Yapilacak('Titrasyon notlarını tamamla'),
    Yapilacak('pH metreyi kontrol et', tamam: true),
  ];

  // Bildirimler: SKT'si yaklaşan/geçen ve stoğu kritik ürünler
  List<Urun> _uyarilar = [];
  StreamSubscription<List<Urun>>? _dinleyici;

  bool _takvimAcik = false;
  late DateTime _gosterilenAy; // açık takvimde görünen ay

  @override
  void initState() {
    super.initState();
    final bugun = DateTime.now();
    _gosterilenAy = DateTime(bugun.year, bugun.month);
    _adiGetir();
    _dinleyici = UrunServisi().urunleriDinle().listen(
          (urunler) => setState(() {
            _uyarilar = urunler.where((u) => u.sktYaklasiyor || u.stokKritik).toList()
              ..sort((a, b) => a.skt.compareTo(b.skt));
          }),
          onError: (_) {}, // okunamazsa bildirim gösterilmez
        );
  }

  @override
  void dispose() {
    _dinleyici?.cancel();
    super.dispose();
  }

  Future<void> _adiGetir() async {
    try {
      final k = await KullaniciServisi().mevcutKullanici();
      if (k != null && mounted) setState(() => _ad = '${k['ad'] ?? ''}');
    } catch (_) {
      // Ad okunamazsa selamlama adsız kalır
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
      children: [
        _ustBaslik(),
        const SizedBox(height: 16),
        _takvimKarti(),
        const SizedBox(height: 22),
        _aktifDeneyKarti(),
        const SizedBox(height: 14),
        _yapilacaklarKarti(),
        const SizedBox(height: 20),
        _sonDeneyler(),
      ],
    );
  }

  void _hazirlaniyorAc(String baslik, IconData ikon) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Hazirlaniyor(baslik: baslik, ikon: ikon)));
  }

  // "Merhaba, Elif" + tarih + bildirim + profil
  Widget _ustBaslik() {
    final bugun = DateTime.now();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_ad.isEmpty ? 'Merhaba' : 'Merhaba, $_ad',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 26, color: AppColors.koyuYesil)),
              const SizedBox(height: 2),
              Text('${tarihYaz(bugun, yil: false)} ${gunler[bugun.weekday - 1]} · İyi çalışmalar',
                  style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _bildirimleriAc,
          tooltip: 'Bildirimler',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            fixedSize: const Size(44, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          icon: Badge(
            isLabelVisible: _uyarilar.isNotEmpty,
            backgroundColor: AppColors.turuncu,
            smallSize: 8,
            child: const Icon(Icons.notifications_none, size: 22, color: AppColors.koyuYesil),
          ),
        ),
        const SizedBox(width: 8),
        // Profil: hesap bilgisi ve çıkış Araçlarım'da
        IconButton(
          onPressed: () => widget.sekmeyeGit(3),
          tooltip: 'Profil',
          style: IconButton.styleFrom(backgroundColor: AppColors.turuncu, fixedSize: const Size(44, 44)),
          icon: _ad.isEmpty
              ? const Icon(Icons.person_outline, size: 22, color: AppColors.koyuYesil)
              : Text(_ad[0],
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
        ),
      ],
    );
  }

  // ---- Takvim: kapalıyken bu hafta, açıkken bütün ay ----

  Widget _takvimKarti() {
    final bugun = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              if (_takvimAcik) _ayOku(Icons.chevron_left, 'Önceki ay', -1) else const SizedBox(width: 4),
              Text(
                _takvimAcik
                    ? '${aylar[_gosterilenAy.month - 1]} ${_gosterilenAy.year}'
                    : aylar[bugun.month - 1],
                style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil),
              ),
              if (_takvimAcik) _ayOku(Icons.chevron_right, 'Sonraki ay', 1),
              const Spacer(),
              _baglanti(_takvimAcik ? 'Kapat' : 'Takvimi aç', () {
                setState(() {
                  _takvimAcik = !_takvimAcik;
                  _gosterilenAy = DateTime(bugun.year, bugun.month); // hep bu aydan başla
                });
              }),
            ],
          ),
          if (_takvimAcik) _ayGorunumu(bugun) else _haftaGorunumu(bugun),
        ],
      ),
    );
  }

  Widget _ayOku(IconData ikon, String aciklama, int fark) {
    return IconButton(
      onPressed: () => setState(() {
        _gosterilenAy = DateTime(_gosterilenAy.year, _gosterilenAy.month + fark);
      }),
      tooltip: aciklama,
      visualDensity: VisualDensity.compact,
      icon: Icon(ikon, size: 20, color: AppColors.vurguYesil),
    );
  }

  Widget _haftaGorunumu(DateTime bugun) {
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _gunKutusu(
              DateTime(bugun.year, bugun.month, bugun.day - bugun.weekday + 1 + i),
              bugun,
              gunAdi: kisaGunler[i],
            ),
          ),
      ],
    );
  }

  Widget _ayGorunumu(DateTime bugun) {
    final bosluk = _gosterilenAy.weekday - 1; // ayın ilk gününden önceki boş kutular
    final gunSayisi = DateTime(_gosterilenAy.year, _gosterilenAy.month + 1, 0).day;
    return Column(
      children: [
        Row(
          children: [
            for (final g in kisaGunler)
              Expanded(
                child: Text(g,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: AppColors.griYazi)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var satir = 0; satir * 7 < bosluk + gunSayisi; satir++)
          Row(
            children: [
              for (var sutun = 0; sutun < 7; sutun++)
                Expanded(
                  child: Builder(builder: (_) {
                    final gun = satir * 7 + sutun - bosluk + 1;
                    if (gun < 1 || gun > gunSayisi) return const SizedBox(height: 36);
                    return _gunKutusu(DateTime(_gosterilenAy.year, _gosterilenAy.month, gun), bugun);
                  }),
                ),
            ],
          ),
      ],
    );
  }

  // Tek gün; bugün turuncu
  Widget _gunKutusu(DateTime gun, DateTime bugun, {String? gunAdi}) {
    final secili = gun.year == bugun.year && gun.month == bugun.month && gun.day == bugun.day;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      padding: EdgeInsets.symmetric(vertical: gunAdi == null ? 7 : 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: secili ? AppColors.turuncu : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (gunAdi != null) ...[
            Text(gunAdi,
                style: TextStyle(fontSize: 12, color: secili ? AppColors.koyuYesil : AppColors.griYazi)),
            const SizedBox(height: 4),
          ],
          Text('${gun.day}',
              style: const TextStyle(
                  fontSize: 14, height: 1.4, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
        ],
      ),
    );
  }

  // ---- Devam eden deney ----

  Widget _aktifDeneyKarti() {
    return _bantliKart(
      bantRengi: AppColors.bant,
      bantSolda: true,
      renk: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, size: 16, color: AppColors.vurguYesil),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('AKTİF DENEY', style: TextStyle(fontSize: 12, color: AppColors.vurguYesil)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(12)),
                child: const Text('Devam ediyor',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.vurguYesil)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Asit–Baz Titrasyonu',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 4),
          const Text('Deney bilgilerini ve ölçümlerini kaydetmeye devam edebilirsin.',
              style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _bilgiCipi(Icons.science_outlined, '3 kimyasal'),
              _bilgiCipi(Icons.schedule, 'Başlangıç 10:24'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 7,
                child: FilledButton(
                  onPressed: () => _hazirlaniyorAc('Deney Bilgileri', Icons.science_outlined),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.koyuYesil,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _butonIcerigi(Icons.play_arrow_outlined, 'Deneye devam et'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: OutlinedButton(
                  onPressed: () => _hazirlaniyorAc('Deney Bilgileri', Icons.science_outlined),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.koyuYesil,
                    side: const BorderSide(color: AppColors.kenar),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _butonIcerigi(Icons.check_circle_outline, 'Deneyi bitir'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Dar telefonda taşmak yerine küçülen buton yazısı
  Widget _butonIcerigi(IconData ikon, String yazi) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          Icon(ikon, size: 20),
          const SizedBox(width: 6),
          Text(yazi, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ---- Yapılacaklar ----

  Widget _yapilacaklarKarti() {
    return Padding(
      padding: const EdgeInsets.only(left: 40), // Figma'da sağa kaymış not kâğıdı
      child: _bantliKart(
        bantRengi: const Color(0xFFB2DACD),
        bantSolda: false,
        renk: AppColors.seftali,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Yapılacaklarım',
                      style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                ),
                IconButton(
                  onPressed: _yapilacakEkle,
                  tooltip: 'Yapılacak ekle',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.koyuSeftali,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add, size: 20, color: AppColors.koyuYesil),
                ),
              ],
            ),
            if (_yapilacaklar.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Yapılacak işin yok. + ile ekleyebilirsin.',
                    style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
              ),
            for (final y in _yapilacaklar) _yapilacakSatiri(y),
          ],
        ),
      ),
    );
  }

  // Dokununca işaretlenir; tamamlananın yanında silme butonu çıkar
  Widget _yapilacakSatiri(Yapilacak y) {
    return InkWell(
      onTap: () => setState(() => y.tamam = !y.tamam),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Checkbox(
            value: y.tamam,
            onChanged: (_) => setState(() => y.tamam = !y.tamam),
            activeColor: AppColors.vurguYesil,
            fillColor: y.tamam ? null : const WidgetStatePropertyAll(Colors.white),
            side: const BorderSide(color: AppColors.kenar),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              y.metin,
              style: TextStyle(
                fontSize: 14,
                color: y.tamam ? AppColors.griYazi : AppColors.koyuYesil,
                decoration: y.tamam ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (y.tamam)
            IconButton(
              onPressed: () => setState(() => _yapilacaklar.remove(y)),
              tooltip: 'Sil',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 16, color: AppColors.griYazi),
            ),
        ],
      ),
    );
  }

  Future<void> _yapilacakEkle() async {
    var yazi = '';
    final yeni = await _altPencere<String>(
      (context) => Padding(
        // Klavye açılınca pencere yukarı çıksın
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _pencereBasligi('Yapılacak ekle'),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => yazi = v,
              onSubmitted: (v) => Navigator.pop(context, v),
              decoration: InputDecoration(
                hintText: 'Örn. Büretleri temizle',
                hintStyle: const TextStyle(color: AppColors.griYazi),
                filled: true,
                fillColor: AppColors.girdiZemin,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, yazi),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.koyuYesil,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );
    final metin = yeni?.trim() ?? '';
    if (metin.isEmpty || !mounted) return;
    setState(() => _yapilacaklar.add(Yapilacak(metin)));
  }

  // ---- Bildirimler ----

  Future<void> _bildirimleriAc() async {
    final envantereGit = await _altPencere<bool>(
      (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          _pencereBasligi('Bildirimler'),
          const SizedBox(height: 8),
          if (_uyarilar.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Yeni bildirimin yok.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.griYazi)),
            ),
          for (final u in _uyarilar)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.seftali,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => Navigator.pop(context, true),
                  leading: const Icon(Icons.warning_amber_rounded, color: AppColors.uyari),
                  title: Text(u.ad,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  subtitle: Text(_uyariYazisi(u),
                      style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.griYazi),
                ),
              ),
            ),
        ],
      ),
    );
    if (envantereGit == true && mounted) widget.sekmeyeGit(1);
  }

  String _uyariYazisi(Urun u) {
    return [
      if (u.sktGecti) 'SKT geçti: ${tarihYaz(u.skt)}' else if (u.sktYaklasiyor) 'SKT yaklaşıyor: ${tarihYaz(u.skt)}',
      if (u.stokKritik) 'Stok kritik: ${u.miktarYaz(u.miktar)}',
    ].join(' · ');
  }

  // ---- Son deneyler ----

  Widget _sonDeneyler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Son deneylerim',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
            ),
            _baglanti('Tümünü gör', () => widget.sekmeyeGit(2)),
          ],
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: () => widget.sekmeyeGit(2),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: const CircleAvatar(
              backgroundColor: AppColors.turuncu,
              child: Icon(Icons.local_fire_department_outlined, size: 20, color: AppColors.koyuYesil),
            ),
            title: const Text('Alev Testi',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
            subtitle: const Text('Dün · 4 kimyasal · Tamamlandı',
                style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
            trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.griYazi),
          ),
        ),
      ],
    );
  }

  // ---- Küçük yardımcı parçalar ----

  // Üst kenarına bant yapıştırılmış defter kartı
  Widget _bantliKart({
    required Color bantRengi,
    required bool bantSolda,
    required Color renk,
    required Widget child,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: renk,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
        Positioned(
          top: -8,
          left: bantSolda ? 28 : null,
          right: bantSolda ? null : 28,
          child: IgnorePointer(child: Container(width: 66, height: 15, color: bantRengi)),
        ),
      ],
    );
  }

  Widget _baglanti(String yazi, VoidCallback dokun) {
    return TextButton(
      onPressed: dokun,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.vurguYesil,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(yazi),
    );
  }

  Widget _bilgiCipi(IconData ikon, String yazi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: AppColors.vurguYesil),
          const SizedBox(width: 5),
          Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        ],
      ),
    );
  }

  Future<T?> _altPencere<T>(WidgetBuilder icerik) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: icerik,
    );
  }

  Widget _pencereBasligi(String yazi) {
    return Row(
      children: [
        Expanded(child: Text(yazi, style: const TextStyle(fontSize: 20, color: AppColors.koyuYesil))),
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Kapat',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.girdiZemin,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.close, size: 20, color: AppColors.koyuYesil),
        ),
      ],
    );
  }
}

// Bir yapılacak iş: metni ve tamamlanıp tamamlanmadığı
class Yapilacak {
  final String metin;
  bool tamam;
  Yapilacak(this.metin, {this.tamam = false});
}
