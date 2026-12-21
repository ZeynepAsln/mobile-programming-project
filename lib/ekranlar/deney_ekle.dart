import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/urun_servisi.dart';
import 'package:lab_app/servisler/deney_servisi.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';

class DeneyEkle extends StatefulWidget {
  const DeneyEkle({super.key});

  @override
  State<DeneyEkle> createState() => _DeneyEkleState();
}

class _DeneyEkleState extends State<DeneyEkle> {
  final _deneyServisi = DeneyServisi();
  late final Future<Map<String, dynamic>?> _kullanici = KullaniciServisi().mevcutKullanici();
  final List<Urun> _secilenler = [];
  bool _kaydediliyor = false;

  void _bilgi(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  @override
  Widget build(BuildContext context) {
    final gerekce = _deneyServisi.onayGerekcesi(_secilenler);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.arkaPlan,
        title: const Text('Deney Ekle'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('Ürün seçimi'),
              backgroundColor: AppColors.naneYesili,
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Kimyasal şişelerini tek tek tara', style: TextStyle(color: AppColors.griYazi)),
          const SizedBox(height: 12),
          _taramaKarti(),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text('Seçilen ürünler',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
              ),
              Text('${_secilenler.length} ürün', style: const TextStyle(color: AppColors.griYazi)),
            ],
          ),
          const SizedBox(height: 8),
          if (_secilenler.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: const Center(
                child: Text('Taradığın ürünler burada görünecek.', style: TextStyle(color: AppColors.griYazi)),
              ),
            ),
          for (final u in _secilenler) _secilenSatiri(u),
          if (gerekce != null) ...[
            const SizedBox(height: 12),
            _onayUyarisi(gerekce),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _secilenler.isEmpty || _kaydediliyor ? null : _tamamla,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.koyuYesil,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.arrow_forward),
            label: Text(_kaydediliyor ? 'Kaydediliyor...' : 'Ürün seçimini tamamla'),
          ),
        ],
      ),
    );
  }

  // NFC alanı, QR butonu ve "İsimle ekle"
  Widget _taramaKarti() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NFC ile ürün ekle', style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Tarayıcı hazır', style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _bilgi('QR okuma kamera ister, simülatörde çalışmaz. Sonraki sürümde eklenecek.'),
                icon: const Icon(Icons.qr_code_scanner, size: 18),
                label: const Text('QR ile tara'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _bilgi('NFC gerçek bir iPhone gerektirir. Şimdilik "İsimle ekle"yi kullan.'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(20)),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.contactless_outlined, size: 32, color: AppColors.koyuYesil),
                  ),
                  SizedBox(height: 12),
                  Text('Şişeyi telefonun arkasına yaklaştır',
                      textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 4),
                  Text('Okutulduğunda ürün aşağıdaki listeye eklenir.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isimleEkle,
            icon: const Icon(Icons.keyboard_outlined),
            label: const Text('İsimle ekle'),
          ),
        ],
      ),
    );
  }

  Widget _secilenSatiri(Urun u) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.naneYesili,
            child: Icon(u.onayGerekli ? Icons.lock_outline : Icons.science_outlined,
                size: 18, color: AppColors.koyuYesil),
          ),
          title: Text(u.ad, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${u.qrKod.isEmpty ? 'Etiketsiz' : u.qrKod} · ${u.miktarYaz(u.miktar)}'),
          trailing: IconButton(
            onPressed: () => setState(() => _secilenler.remove(u)),
            icon: const Icon(Icons.remove_circle_outline, color: AppColors.turuncu),
          ),
        ),
      ),
    );
  }

  Widget _onayUyarisi(String gerekce) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.seftali, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_outlined, color: AppColors.turuncu),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bu deney yönetici onayı gerektirecek',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                const SizedBox(height: 4),
                Text(gerekce, style: const TextStyle(fontSize: 12, color: AppColors.koyuYesil)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Alttan açılan listeden ürün seç
  Future<void> _isimleEkle() async {
    final secilen = await showModalBottomSheet<Urun>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.arkaPlan,
      builder: (_) => _UrunSecici(haric: _secilenler.map((u) => u.id).toSet()),
    );
    if (secilen != null) setState(() => _secilenler.add(secilen));
  }

  // Deney adını sor, sonra Firestore'a kaydet
  Future<void> _tamamla() async {
    final onayGerekli = _deneyServisi.onayGerekcesi(_secilenler) != null;
    final ad = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _DeneyAdiSayfasi(onayGerekli: onayGerekli),
    );
    if (ad == null || ad.isEmpty) return;

    setState(() => _kaydediliyor = true);
    try {
      final kullanici = await _kullanici;
      if (kullanici == null) throw Exception('Kullanıcı bilgisi bulunamadı.');
      final durum = await _deneyServisi.deneyBaslat(ad: ad, urunler: _secilenler, kullanici: kullanici);
      if (!mounted) return;
      _bilgi(durum == 'onay_bekliyor' ? '"$ad" yönetici onayına gönderildi.' : '"$ad" başladı.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      _bilgi('Kaydedilemedi: $e');
    }
  }
}

// ---- Alttan açılan ürün seçme listesi ----
class _UrunSecici extends StatefulWidget {
  final Set<String> haric; // zaten seçilmiş olanlar listede çıkmasın
  const _UrunSecici({required this.haric});

  @override
  State<_UrunSecici> createState() => _UrunSeciciState();
}

class _UrunSeciciState extends State<_UrunSecici> {
  late final Stream<List<Urun>> _akis = UrunServisi().urunleriDinle();
  String _arama = '';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(
          children: [
            const Text('İsimle ürün ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _arama = v.toLowerCase().trim()),
              decoration: InputDecoration(
                hintText: 'Ürün adı veya formül',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<List<Urun>>(
                stream: _akis,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final liste = snapshot.data!
                      .where((u) =>
                          !widget.haric.contains(u.id) &&
                          (u.ad.toLowerCase().contains(_arama) || u.formul.toLowerCase().contains(_arama)))
                      .toList()
                    ..sort((a, b) => a.ad.compareTo(b.ad));
                  if (liste.isEmpty) return const Center(child: Text('Uygun ürün yok.'));
                  return ListView.builder(
                    itemCount: liste.length,
                    itemBuilder: (context, i) {
                      final u = liste[i];
                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        child: ListTile(
                          title: Text(u.ad),
                          subtitle: Text('${u.konum} · ${u.miktarYaz(u.miktar)}'),
                          trailing: u.onayGerekli ? const Icon(Icons.lock_outline, size: 18) : null,
                          onTap: () => Navigator.pop(context, u),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Alttan açılan "Deney adı" sayfası ----
class _DeneyAdiSayfasi extends StatefulWidget {
  final bool onayGerekli;
  const _DeneyAdiSayfasi({required this.onayGerekli});

  @override
  State<_DeneyAdiSayfasi> createState() => _DeneyAdiSayfasiState();
}

class _DeneyAdiSayfasiState extends State<_DeneyAdiSayfasi> {
  final _ad = TextEditingController();

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Deney adı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const Text('Bu ad deney kayıtlarında ve kütüphanede görünecek.',
              style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
          const SizedBox(height: 12),
          TextField(
            controller: _ad,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Örn. Asit–Baz Titrasyonu',
              filled: true,
              fillColor: AppColors.arkaPlan,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, size: 18, color: AppColors.koyuYesil),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.onayGerekli
                        ? 'Devam ettiğinde ürünler kontrol edilir ve yönetici onayına gönderilir.'
                        : 'Seçtiğin ürünler onay gerektirmiyor, deney hemen başlar.',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                // Ad boşken buton pasif kalır
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _ad,
                  builder: (context, deger, _) => FilledButton.icon(
                    onPressed: deger.text.trim().isEmpty ? null : () => Navigator.pop(context, _ad.text.trim()),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.koyuYesil),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(widget.onayGerekli ? 'Onaya gönder' : 'Deneyi başlat'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}