import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/servisler/urun_servisi.dart';

class Envanter extends StatefulWidget {
  const Envanter({super.key});

  @override
  State<Envanter> createState() => _EnvanterState();
}

class _EnvanterState extends State<Envanter> {
  String _arama = '';
  String? _acikUrunId; // ayrıntısı açık olan ürün
  Urun? _sonDokunulan; // listenin altındaki "... ayrıntıları açıldı" yazısı için
  bool _yukleniyor = false;

  // Filtreler; null = Tümü
  bool _filtreAcik = false;
  String? _konum;
  String? _skt;
  String? _stok;
  String? _tehlike;

  int get _filtreSayisi => [_konum, _skt, _stok, _tehlike].where((f) => f != null).length;

  // Ürün aramaya ve seçili filtrelerin hepsine uyuyor mu?
  bool _uyuyor(Urun u) {
    final aramaUyuyor = [u.ad, u.formul, u.casNo, u.qrKod].any((a) => aramaMetni(a).contains(_arama));
    final sktUyuyor = switch (_skt) {
      'Geçmiş' => u.sktGecti,
      'Yaklaşan' => u.sktYaklasiyor && !u.sktGecti,
      'Uygun' => !u.sktYaklasiyor,
      _ => true,
    };
    final stokUyuyor = switch (_stok) {
      'Kritik' => u.stokKritik,
      'Yeterli' => !u.stokKritik,
      _ => true,
    };
    return aramaUyuyor &&
        sktUyuyor &&
        stokUyuyor &&
        (_konum == null || u.konum == _konum) &&
        (_tehlike == null || u.tehlike == _tehlike);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: lab,
      builder: (context, _) {
        if (lab.urunHatasi != null) {
          return Center(child: Text('Bir hata oluştu: ${lab.urunHatasi}'));
        }
        if (!lab.urunlerHazir) {
          return const Center(child: CircularProgressIndicator());
        }

        final tumu = lab.urunler;
        if (tumu.isEmpty) return _bosDurum();

        final filtreli = tumu.where(_uyuyor).toList();
        final gecenler = filtreli.where((u) => u.sktGecti).toList()..sort((a, b) => a.skt.compareTo(b.skt));
        final yaklasanlar = filtreli.where((u) => u.sktYaklasiyor && !u.sktGecti).toList()
          ..sort((a, b) => a.skt.compareTo(b.skt));
        final digerleri = filtreli.where((u) => !u.sktYaklasiyor).toList()
          ..sort((a, b) => aramaMetni(a.ad).compareTo(aramaMetni(b.ad)));

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            _baslik(tumu.length),
            const SizedBox(height: 16),
            _aramaKutusu(),
            const SizedBox(height: 10),
            _filtrePaneli(),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text('Ürünler',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                ),
                Text('${filtreli.length} sonuç',
                    style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
              ],
            ),
            if (gecenler.isNotEmpty) ...[
              _bolumBasligi(Icons.block, "SKT'Sİ GEÇENLER", AppColors.uyari),
              for (final u in gecenler) _urunKarti(u, vurgulu: true),
            ],
            if (yaklasanlar.isNotEmpty) ...[
              _bolumBasligi(Icons.warning_amber_rounded, "SKT'Sİ YAKLAŞANLAR", AppColors.uyari),
              for (final u in yaklasanlar) _urunKarti(u, vurgulu: true),
            ],
            if (digerleri.isNotEmpty) ...[
              _bolumBasligi(Icons.sort_by_alpha, 'DİĞER ÜRÜNLER · A–Z', AppColors.griYazi),
              for (final u in digerleri) _urunKarti(u),
            ],
            if (filtreli.isEmpty) _sonucYok(),
            if (filtreli.any((u) => u.id == _sonDokunulan?.id))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    _acikUrunId == null
                        ? 'Ürün ayrıntıları kapatıldı'
                        : '${_sonDokunulan!.ad} ayrıntıları açıldı',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
              ),
          ],
        );
      },
    );
  }

  Widget _baslik(int adet) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Envanter', style: TextStyle(fontSize: 28, color: AppColors.koyuYesil)),
              SizedBox(height: 2),
              Text('Kimyasal ürünler ve şişeler', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(14)),
          child: Text('$adet ürün',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.vurguYesil)),
        ),
      ],
    );
  }

  Widget _aramaKutusu() {
    return TextField(
      onChanged: (deger) => setState(() => _arama = aramaMetni(deger)),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Ürün, formül, CAS veya QR ara',
        hintStyle: const TextStyle(fontSize: 15, color: AppColors.griYazi),
        prefixIcon: const Icon(Icons.search, color: AppColors.griYazi),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // Dokununca açılan filtre kartı (Figma: "04 - Envanter — Filtreler")
  Widget _filtrePaneli() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _filtreAcik = !_filtreAcik),
            child: SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(Icons.tune, size: 20, color: AppColors.vurguYesil),
                    const SizedBox(width: 10),
                    const Text('Filtrele',
                        style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                    if (_filtreSayisi > 0) ...[
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.turuncu,
                        child: Text('$_filtreSayisi',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                      ),
                    ],
                    const Spacer(),
                    if (_filtreSayisi > 0)
                      TextButton(
                        onPressed: _filtreleriTemizle,
                        style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
                        child: const Text('Temizle'),
                      ),
                    Icon(_filtreAcik ? Icons.expand_less : Icons.expand_more,
                        size: 20, color: AppColors.griYazi),
                  ],
                ),
              ),
            ),
          ),
          if (_filtreAcik)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      _filtreSecici('Konum', _konum, const ['Aktif Dolap', 'Depo Dolap'], (v) => _konum = v),
                      const SizedBox(width: 10),
                      _filtreSecici('SKT', _skt, const ['Yaklaşan', 'Geçmiş', 'Uygun'], (v) => _skt = v),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _filtreSecici('Stok', _stok, const ['Kritik', 'Yeterli'], (v) => _stok = v),
                      const SizedBox(width: 10),
                      _filtreSecici('Tehlike', _tehlike, tehlikeSiniflari, (v) => _tehlike = v),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Etiketli açılır liste; ilk seçenek "Tümü" (null)
  Widget _filtreSecici(String etiket, String? deger, List<String> secenekler, void Function(String?) ata) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiket, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
          const SizedBox(height: 4),
          Container(
            height: 46,
            padding: const EdgeInsets.only(left: 12, right: 8),
            decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: deger,
                isExpanded: true,
                focusColor: Colors.transparent,
                icon: const Icon(Icons.expand_more, size: 18, color: AppColors.griYazi),
                style: const TextStyle(fontSize: 14, color: AppColors.koyuYesil),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tümü')),
                  for (final s in secenekler)
                    DropdownMenuItem(value: s, child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => ata(v)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _filtreleriTemizle() {
    setState(() {
      _konum = null;
      _skt = null;
      _stok = null;
      _tehlike = null;
    });
  }

  Widget _sonucYok() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 36, color: AppColors.griYazi),
          const SizedBox(height: 8),
          const Text('Aramana uygun ürün bulunamadı.', style: TextStyle(color: AppColors.griYazi)),
          if (_filtreSayisi > 0)
            TextButton(
              onPressed: _filtreleriTemizle,
              style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
              child: const Text('Filtreleri temizle'),
            ),
        ],
      ),
    );
  }

  Widget _bolumBasligi(IconData ikon, String yazi, Color renk) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          Icon(ikon, size: 16, color: renk),
          const SizedBox(width: 6),
          Text(yazi, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: renk)),
        ],
      ),
    );
  }

  // Bir ürün satırı; dokununca ayrıntılar açılır/kapanır
  Widget _urunKarti(Urun u, {bool vurgulu = false}) {
    final acik = _acikUrunId == u.id;

    String altYazi;
    if (vurgulu) {
      altYazi = '${u.sktGecti ? 'SKT geçti:' : 'SKT'} ${tarihYaz(u.skt, yil: false)} · ${u.konum}';
    } else if (u.onayGerekli) {
      altYazi = '${u.konum} · Yönetici aktarımı gerekli';
    } else {
      altYazi = '${u.konum} · SKT ${tarihYaz(u.skt)}';
    }

    IconData ikon = Icons.science_outlined;
    if (u.onayGerekli) {
      ikon = Icons.lock_outline;
    } else if (u.tehlike == 'Yanıcı') {
      ikon = Icons.local_fire_department_outlined;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: vurgulu ? AppColors.seftali : Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() {
            _acikUrunId = acik ? null : u.id;
            _sonDokunulan = u;
          }),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: vurgulu ? AppColors.koyuSeftali : AppColors.naneYesili,
                      child: Icon(ikon, size: 18, color: AppColors.koyuYesil),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.ad,
                              style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                          const SizedBox(height: 2),
                          Text(altYazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          u.miktarYaz(u.miktar),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: u.stokKritik ? AppColors.uyari : AppColors.koyuYesil,
                          ),
                        ),
                        Icon(acik ? Icons.expand_less : Icons.expand_more, size: 18, color: AppColors.griYazi),
                      ],
                    ),
                  ],
                ),
                if (acik) _ayrintilar(u, vurgulu),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ürün ayrıntıları (Figma: "03 - Envanter — Ürün Ayrıntısı")
  Widget _ayrintilar(Urun u, bool vurgulu) {
    final formulCas = [u.formul, u.casNo].where((y) => y.isNotEmpty).join(' · ');
    final bilgiler = [
      ('QR kodu', u.qrKod, null),
      ('Formül / CAS', formulCas, null),
      ('Konsantrasyon', u.konsantrasyon, null),
      ('Dolap', u.konum, null),
      ('Mevcut stok', u.stokKritik ? '${u.miktarYaz(u.miktar)} (kritik)' : u.miktarYaz(u.miktar),
          u.stokKritik ? AppColors.uyari : null),
      ('Başlangıç miktarı', u.miktarYaz(u.baslangicMiktari), null),
      ('SKT', tarihYaz(u.skt), u.sktGecti ? AppColors.uyari : null),
      ('Kritik stok', u.miktarYaz(u.kritikSeviye), null),
      ('Tehlike', u.tehlike, null),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: vurgulu ? AppColors.koyuSeftali : AppColors.kenar),
          const SizedBox(height: 6),
          for (var i = 0; i < bilgiler.length; i += 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _bilgi(bilgiler[i])),
                  const SizedBox(width: 12),
                  Expanded(child: i + 1 < bilgiler.length ? _bilgi(bilgiler[i + 1]) : const SizedBox()),
                ],
              ),
            ),
          if (u.not.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _bilgi(('Ek not', u.not, null)),
            ),
          if (u.depoda && !u.sktGecti) _aktarimButonu(u),
        ],
      ),
    );
  }

  // Depodaki ürün: öğretmen aktarım ister, yönetici aktif dolaba taşır
  Widget _aktarimButonu(Urun u) {
    final istendi = lab.aktarimIstenen.contains(u.id);
    final VoidCallback? dokun;
    final String yazi;
    if (lab.yonetici) {
      yazi = 'Aktif dolaba taşı';
      dokun = () async {
        final evet = await onayIste(
          context,
          baslik: 'Aktif dolaba taşınsın mı?',
          metin: '${u.ad} artık deneylerde kullanılabilir.',
          evet: 'Taşı',
        );
        if (evet) lab.aktifDolabaAl(u);
      };
    } else {
      yazi = istendi ? 'Aktarım istendi, yönetici bekleniyor' : 'Aktarım iste';
      dokun = istendi ? null : () => lab.aktarimIste(u);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: AnaButon(yazi, ikon: Icons.swap_horiz, dokun: dokun),
    );
  }

  // (etiket, değer, özel renk)
  Widget _bilgi((String, String, Color?) bilgi) {
    final (etiket, deger, renk) = bilgi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiket, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        const SizedBox(height: 2),
        Text(deger.isEmpty ? '-' : deger,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: renk ?? AppColors.koyuYesil)),
      ],
    );
  }

  // Veritabanı boşken görünen ekran
  Widget _bosDurum() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.griYazi),
            const SizedBox(height: 12),
            const Text('Envanterde henüz ürün yok.', style: TextStyle(color: AppColors.koyuYesil)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _yukleniyor ? null : _ornekleriYukle,
              style: FilledButton.styleFrom(backgroundColor: AppColors.koyuYesil),
              icon: const Icon(Icons.download),
              label: Text(_yukleniyor ? 'Yükleniyor...' : 'Örnek ürünleri yükle'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ornekleriYukle() async {
    setState(() => _yukleniyor = true);
    try {
      await UrunServisi().ornekUrunleriEkle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Yüklenemedi: $e')));
      }
    }
    if (mounted) setState(() => _yukleniyor = false);
  }
}