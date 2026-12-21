import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/urun_servisi.dart';
import 'package:lab_app/ekranlar/urun_ekle.dart';

class Envanter extends StatefulWidget {
  const Envanter({super.key});

  @override
  State<Envanter> createState() => _EnvanterState();
}

class _EnvanterState extends State<Envanter> {
  final _servis = UrunServisi();
  late final Stream<List<Urun>> _akis = _servis.urunleriDinle();

  String _arama = '';
  String? _konum; // null = tüm dolaplar
  String? _acikUrunId; // ayrıntısı açık olan ürün
  bool _yukleniyor = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Urun>>(
      stream: _akis,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Bir hata oluştu: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tumu = snapshot.data!;
        if (tumu.isEmpty) return _bosDurum();

        // Arama ve dolap filtresi
        final filtreli = tumu.where((u) {
          final aramaUyuyor = u.ad.toLowerCase().contains(_arama) ||
              u.formul.toLowerCase().contains(_arama) ||
              u.casNo.contains(_arama);
          final konumUyuyor = _konum == null || u.konum == _konum;
          return aramaUyuyor && konumUyuyor;
        }).toList();

        final yaklasanlar = filtreli.where((u) => u.sktYaklasiyor).toList()
          ..sort((a, b) => a.skt.compareTo(b.skt));
        final digerleri = filtreli.where((u) => !u.sktYaklasiyor).toList()
          ..sort((a, b) => a.ad.compareTo(b.ad));

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _baslik(tumu.length),
            const SizedBox(height: 16),
            _aramaKutusu(),
            const SizedBox(height: 12),
            _konumFiltresi(),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text('Ürünler',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                ),
                Text('${filtreli.length} sonuç', style: const TextStyle(color: AppColors.griYazi)),
              ],
            ),
            if (yaklasanlar.isNotEmpty) ...[
              _bolumBasligi(Icons.warning_amber_rounded, "SKT'Sİ YAKLAŞANLAR", Colors.red.shade400),
              for (final u in yaklasanlar) _urunKarti(u, vurgulu: true),
            ],
            if (digerleri.isNotEmpty) ...[
              _bolumBasligi(Icons.sort_by_alpha, 'DİĞER ÜRÜNLER · A–Z', AppColors.griYazi),
              for (final u in digerleri) _urunKarti(u),
            ],
            if (filtreli.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Aramana uygun ürün bulunamadı.')),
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
              Text('Envanter',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
              SizedBox(height: 4),
              Text('Kimyasal ürünler ve stoklar', style: TextStyle(color: AppColors.griYazi)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(20)),
          child: Text('$adet ürün', style: const TextStyle(color: AppColors.koyuYesil)),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: AppColors.koyuYesil),
          tooltip: 'Ürün ekle',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UrunEkle()),
          ),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _aramaKutusu() {
    return TextField(
      onChanged: (deger) => setState(() => _arama = deger.toLowerCase().trim()),
      decoration: InputDecoration(
        hintText: 'Ürün, formül veya CAS no ara',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _konumFiltresi() {
    return Wrap(
      spacing: 8,
      children: [
        for (final secenek in const [null, 'Aktif Dolap', 'Depo Dolap'])
          ChoiceChip(
            label: Text(secenek ?? 'Tümü'),
            selected: _konum == secenek,
            selectedColor: AppColors.naneYesili,
            onSelected: (_) => setState(() => _konum = secenek),
          ),
      ],
    );
  }

  Widget _bolumBasligi(IconData ikon, String yazi, Color renk) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          Icon(ikon, size: 16, color: renk),
          const SizedBox(width: 6),
          Text(yazi,
              style: TextStyle(fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w600, color: renk)),
        ],
      ),
    );
  }

  // Bir ürün satırı; dokununca ayrıntılar açılır/kapanır
  Widget _urunKarti(Urun u, {bool vurgulu = false}) {
    final acik = _acikUrunId == u.id;

    String altYazi;
    if (vurgulu) {
      altYazi = 'SKT ${tarihYaz(u.skt, yil: false)} · ${u.konum}';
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
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _acikUrunId = acik ? null : u.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: vurgulu ? Colors.white : AppColors.naneYesili,
                      child: Icon(ikon, size: 18, color: AppColors.koyuYesil),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.ad,
                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                          const SizedBox(height: 2),
                          Text(altYazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          u.miktarYaz(u.miktar),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: u.stokKritik ? Colors.red : AppColors.koyuYesil,
                          ),
                        ),
                        Icon(acik ? Icons.expand_less : Icons.expand_more, size: 18, color: AppColors.griYazi),
                      ],
                    ),
                  ],
                ),
                if (acik) _ayrintilar(u),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ürün ayrıntıları (Figma'daki "Ürün Ayrıntısı")
  Widget _ayrintilar(Urun u) {
    final bilgiler = [
      ['QR no', u.qrKod],
      ['Formül', u.formul],
      ['CAS no', u.casNo],
      ['Konsantrasyon', u.konsantrasyon],
      ['Dolap', u.konum],
      ['Mevcut stok', u.miktarYaz(u.miktar)],
      ['Başlangıç miktarı', u.miktarYaz(u.baslangicMiktari)],
      ['SKT', tarihYaz(u.skt)],
      ['Kritik seviye', u.miktarYaz(u.kritikSeviye)],
      ['Tehlike', u.tehlike],
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          for (var i = 0; i < bilgiler.length; i += 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: _bilgi(bilgiler[i][0], bilgiler[i][1])),
                  Expanded(
                    child: i + 1 < bilgiler.length
                        ? _bilgi(bilgiler[i + 1][0], bilgiler[i + 1][1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          if (u.not.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _bilgi('Ek not', u.not),
            ),
        ],
      ),
    );
  }

  Widget _bilgi(String etiket, String deger) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiket, style: const TextStyle(fontSize: 11, color: AppColors.griYazi)),
        const SizedBox(height: 2),
        Text(deger.isEmpty ? '-' : deger,
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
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
      await _servis.ornekUrunleriEkle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Yüklenemedi: $e')));
      }
    }
    if (mounted) setState(() => _yukleniyor = false);
  }
}