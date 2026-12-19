import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/yapilacaklar.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_ayrinti.dart';
import 'package:lab_app/ekranlar/deney_bilgileri.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';
import 'package:lab_app/ekranlar/takvim.dart';
import 'package:lab_app/ekranlar/yonetici_onayi.dart';

class AnaSayfa extends StatelessWidget {
  const AnaSayfa({super.key});

  // SKT'si yaklaşan/geçen ve stoğu kritik ürünler
  List<Urun> get _uyarilar => lab.urunler.where((u) => u.sktYaklasiyor || u.stokKritik).toList()
    ..sort((a, b) => a.skt.compareTo(b.skt));

  // Yöneticinin karar vereceği aktarım istekleri
  List<Urun> get _aktarimlar =>
      lab.yonetici ? lab.urunler.where((u) => lab.aktarimIstenen.contains(u.id)).toList() : [];

  List<Deney> get _kararBekleyenler => lab.bekleyenler.where(lab.kararVerebilir).toList();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: lab,
      builder: (context, _) => ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
        children: [
          _ustBaslik(context),
          const SizedBox(height: 16),
          _haftaKarti(context),
          const SizedBox(height: 22),
          for (final d in lab.bekleyenler) ...[_bekleyenKarti(context, d), const SizedBox(height: 20)],
          for (final d in lab.aktifler) ...[_aktifDeneyKarti(context, d), const SizedBox(height: 14)],
          if (lab.bekleyenler.isEmpty && lab.aktifler.isEmpty) ...[
            _deneyYokKarti(context),
            const SizedBox(height: 14),
          ],
          _yapilacaklarKarti(context),
          const SizedBox(height: 20),
          _sonDeneyler(context),
        ],
      ),
    );
  }

  // "Merhaba, Elif" + tarih + bildirim + profil
  Widget _ustBaslik(BuildContext context) {
    final bugun = DateTime.now();
    final ad = lab.ad;
    final bildirimVar = _uyarilar.isNotEmpty || _aktarimlar.isNotEmpty || _kararBekleyenler.isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ad.isEmpty ? 'Merhaba' : 'Merhaba, $ad',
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
          onPressed: () => _bildirimleriAc(context),
          tooltip: 'Bildirimler',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            fixedSize: const Size(44, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          icon: Badge(
            isLabelVisible: bildirimVar,
            backgroundColor: AppColors.turuncu,
            smallSize: 8,
            child: const Icon(Icons.notifications_none, size: 22, color: AppColors.koyuYesil),
          ),
        ),
        const SizedBox(width: 8),
        // Profil: hesap bilgisi ve çıkış Araçlarım'da
        IconButton(
          onPressed: () => sekmeyeGit(context, 3),
          tooltip: 'Profil',
          style: IconButton.styleFrom(backgroundColor: AppColors.turuncu, fixedSize: const Size(44, 44)),
          icon: ad.isEmpty
              ? const Icon(Icons.person_outline, size: 22, color: AppColors.koyuYesil)
              : Text(ad[0],
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
        ),
      ],
    );
  }

  // ---- Bu hafta; güne veya "Takvimi aç"a dokununca Takvim açılır ----

  Widget _haftaKarti(BuildContext context) {
    final bugun = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Text(aylar[bugun.month - 1],
                  style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              const Spacer(),
              _baglanti('Takvimi aç', () => sayfaAc(context, const Takvim())),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _gunKutusu(context, DateTime(bugun.year, bugun.month, bugun.day - bugun.weekday + 1 + i)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Tek gün; bugün turuncu, altındaki nokta o gün deney veya plan olduğunu gösterir
  Widget _gunKutusu(BuildContext context, DateTime gun) {
    final bugun = ayniGun(gun, DateTime.now());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: bugun ? AppColors.turuncu : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => sayfaAc(context, Takvim(gun: gun)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              children: [
                Text(kisaGunler[gun.weekday - 1],
                    style: TextStyle(fontSize: 12, color: bugun ? AppColors.koyuYesil : AppColors.griYazi)),
                const SizedBox(height: 4),
                Text('${gun.day}',
                    style: const TextStyle(
                        fontSize: 14, height: 1.4, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                GunNoktasi(gorunur: gunDolu(gun), koyu: bugun),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---- Devam eden ve onay bekleyen deneyler ----

  Widget _aktifDeneyKarti(BuildContext context, Deney d) {
    return _bantliKart(
      bantRengi: AppColors.bant,
      bantSolda: true,
      renk: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, size: 16, color: AppColors.vurguYesil),
              SizedBox(width: 6),
              Expanded(
                child: Text('AKTİF DENEY', style: TextStyle(fontSize: 12, color: AppColors.vurguYesil)),
              ),
              Rozet('Devam ediyor'),
            ],
          ),
          const SizedBox(height: 10),
          Text(d.ad, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 4),
          const Text('Deney bilgilerini ve ölçümlerini kaydetmeye devam edebilirsin.',
              style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _bilgiCipi(Icons.science_outlined, '${d.malzemeler.length} kimyasal'),
              _bilgiCipi(Icons.schedule, 'Başlangıç ${saatYaz(d.baslangic)}'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 7,
                child: FilledButton(
                  onPressed: () => sayfaAc(context, DeneyBilgileri(d)),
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
                  onPressed: () => sayfaAc(context, DeneyBilgileri(d, sonaGit: true)),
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

  Widget _bekleyenKarti(BuildContext context, Deney d) {
    return _bantliKart(
      bantRengi: AppColors.turuncu,
      bantSolda: true,
      renk: AppColors.seftali,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.uyari),
              const SizedBox(width: 6),
              Expanded(
                child: Text(d.aktarildi ? 'İKİNCİL YETKİLİDE' : 'ONAY BEKLİYOR',
                    style: const TextStyle(fontSize: 12, color: AppColors.uyari)),
              ),
              Text('${d.tehlikeliler.length} tehlikeli malzeme',
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
          const SizedBox(height: 10),
          Text(d.ad, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 12),
          AnaButon(lab.kararVerebilir(d) ? 'Karar ver' : 'Onay durumunu gör',
              ikon: Icons.arrow_forward, dokun: () => sayfaAc(context, YoneticiOnayi(d))),
        ],
      ),
    );
  }

  Widget _deneyYokKarti(BuildContext context) {
    return _bantliKart(
      bantRengi: AppColors.bant,
      bantSolda: true,
      renk: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Aktif deneyin yok',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 4),
          const Text('Şişelerini okutarak yeni bir deney başlatabilirsin.',
              style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          const SizedBox(height: 12),
          AnaButon('Deney ekle', ikon: Icons.add, dokun: () => sayfaAc(context, const DeneyEkle())),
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

  Widget _yapilacaklarKarti(BuildContext context) {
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
                  onPressed: () => yapilacakEkle(context),
                  tooltip: 'Yapılacak ekle',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.koyuSeftali,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add, size: 20, color: AppColors.koyuYesil),
                ),
              ],
            ),
            const YapilacakListesi(),
          ],
        ),
      ),
    );
  }

  // ---- Bildirimler ----

  // Pencere, dokunulan bildirimin yapacağı işi döndürür
  Future<void> _bildirimleriAc(BuildContext context) async {
    final bekleyen = _kararBekleyenler;
    final aktarim = _aktarimlar;
    final uyari = _uyarilar;
    final secilen = await altPencere<VoidCallback>(
      context,
      'Bildirimler',
      (pencere) => Column(
        children: [
          if (bekleyen.isEmpty && aktarim.isEmpty && uyari.isEmpty)
            const BosBilgi(Icons.notifications_none, 'Yeni bildirimin yok.'),
          for (final d in bekleyen)
            _bildirim(pencere, Icons.verified_user_outlined, d.ad, '${d.ogretmen} onay bekliyor',
                () => sayfaAc(context, YoneticiOnayi(d))),
          for (final u in aktarim)
            _bildirim(pencere, Icons.swap_horiz, u.ad, 'Aktif dolaba aktarım istendi · onaylamak için dokun',
                () => lab.aktifDolabaAl(u)),
          for (final u in uyari)
            _bildirim(pencere, Icons.warning_amber_rounded, u.ad, _uyariYazisi(u), () => sekmeyeGit(context, 1)),
        ],
      ),
    );
    secilen?.call();
  }

  Widget _bildirim(BuildContext pencere, IconData ikon, String baslik, String yazi, VoidCallback yapilacak) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.seftali,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: () => Navigator.pop(pencere, yapilacak),
          leading: Icon(ikon, color: AppColors.uyari),
          title: Text(baslik,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          subtitle: Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
          trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.griYazi),
        ),
      ),
    );
  }

  String _uyariYazisi(Urun u) {
    return [
      if (u.sktGecti) 'SKT geçti: ${tarihYaz(u.skt)}' else if (u.sktYaklasiyor) 'SKT yaklaşıyor: ${tarihYaz(u.skt)}',
      if (u.stokKritik) 'Stok kritik: ${u.miktarYaz(u.miktar)}',
    ].join(' · ');
  }

  // ---- Son deneyler ----

  Widget _sonDeneyler(BuildContext context) {
    final son = lab.gecmis.firstOrNull;
    final yanici = son?.malzemeler.any((m) => m.tehlike == 'Yanıcı') ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Son deneylerim',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
            ),
            _baglanti('Tümünü gör', () {
              gecmisiGoster.value = true;
              sekmeyeGit(context, 2);
            }),
          ],
        ),
        if (son != null)
          Kart(
            ic: EdgeInsets.zero,
            child: ListTile(
              onTap: () => sayfaAc(context, DeneyAyrinti(deney: son)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              leading: CircleAvatar(
                backgroundColor: AppColors.turuncu,
                child: Icon(yanici ? Icons.local_fire_department_outlined : Icons.science_outlined,
                    size: 20, color: AppColors.koyuYesil),
              ),
              title: Text(son.ad,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              subtitle: Text('${gunYaz(son.baslangic)} · ${son.malzemeler.length} kimyasal · Tamamlandı',
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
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
}
