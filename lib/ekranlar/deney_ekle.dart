import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/parcalar/sise_okutma.dart';
import 'package:lab_app/parcalar/tarama_alani.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_bilgileri.dart';
import 'package:lab_app/ekranlar/yonetici_onayi.dart';

// Yeni deney: şişeleri tara, deneye ad ver, gerekiyorsa onaya gönder
class DeneyEkle extends StatefulWidget {
  final String? deneyAdi; // kütüphaneden veya takvimden gelince hazır gelir
  const DeneyEkle({super.key, this.deneyAdi});

  @override
  State<DeneyEkle> createState() => _DeneyEkleState();
}

class _DeneyEkleState extends State<DeneyEkle> {
  bool _qrModu = false;
  bool _araniyor = false;
  final List<Urun> _secilen = [];
  late String _ad = widget.deneyAdi ?? '';

  Set<String> get _idler => {for (final u in _secilen) u.id};

  void _ekle(Urun? u) {
    if (urunUygunMu(context, u, _idler)) setState(() => _secilen.add(u!));
  }

  Future<void> _okut() async {
    setState(() => _araniyor = true);
    final u = await siseOkut(_idler);
    if (!mounted) return;
    setState(() => _araniyor = false);
    _ekle(u);
  }

  Future<void> _isimleEkle() async {
    final u = await isimleSec(context, _idler);
    if (u != null && mounted) _ekle(u);
  }

  @override
  Widget build(BuildContext context) {
    final bos = _secilen.isEmpty;
    final hazir = widget.deneyAdi == null ? null : lab.hazirBul(widget.deneyAdi!);
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(deneyEkleAcik: true),
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            const SayfaBasligi(
              baslik: 'Deney Ekle',
              altBaslik: 'Kimyasal şişelerini tek tek tara',
              sag: Rozet('Ürün seçimi'),
            ),
            const SizedBox(height: 14),
            if (hazir != null) ...[
              _gerekliler(hazir),
              const SizedBox(height: 10),
            ],
            Kart(
              ic: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TaramaAlani(
                    qrModu: _qrModu,
                    islem: 'ürün ekle',
                    nfcDurumu: bos ? 'Tarayıcı hazır' : 'Yeni tarama için hazır',
                    nfcBaslik: bos ? 'Şişeyi telefonun arkasına yaklaştır' : 'Yeni bir şişe okutabilirsin',
                    nfcAciklama: bos
                        ? 'Okutulduğunda ürün aşağıdaki listeye eklenir.'
                        : 'Eklenen ürün listede kalır, tarayıcı yeniden aktifleşir.',
                    qrYazisi: 'Kamerayı QR koduna tut',
                    araniyor: _araniyor,
                    modDegistir: () => setState(() => _qrModu = !_qrModu),
                    okut: _okut,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isimleEkle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.koyuYesil,
                      side: const BorderSide(color: AppColors.kenar),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.keyboard_alt_outlined, size: 20),
                    label: const Text('İsimle ekle', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text('${_secilen.length} ürün',
                textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            const SizedBox(height: 8),
            if (bos)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  _araniyor ? 'Ürün bulunduğunda listeye otomatik eklenecek.' : 'Taradığın ürünler burada görünecek.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi),
                ),
              ),
            for (final u in _secilen) _urunSatiri(u),
            const SizedBox(height: 8),
            AnaButon('Ürün seçimini tamamla',
                ikon: Icons.arrow_forward, dokun: bos || _araniyor ? null : _adSor),
            const SizedBox(height: 8),
            Text(
              _araniyor ? 'Ürün envanterde aranıyor...' : (bos ? '' : '${_secilen.length} ürün deneye eklendi.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.griYazi),
            ),
          ],
        ),
      ),
    );
  }

  // Kütüphaneden gelindiyse o deneyin malzemeleri; eklenenler işaretli
  Widget _gerekliler(HazirDeney h) {
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${h.ad} için gerekenler',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in h.malzemeler)
                _secilen.any((u) => u.id == lab.stoktaBul(m)?.id)
                    ? Rozet(m.ad, ikon: Icons.check)
                    : Rozet(m.ad, renk: AppColors.griYazi, zemin: AppColors.girdiZemin),
            ],
          ),
        ],
      ),
    );
  }

  Widget _urunSatiri(Urun u) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Kart(
        ic: const EdgeInsets.fromLTRB(10, 8, 4, 8),
        child: Row(
          children: [
            KimyasalIkonu(u.tehlike),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u.ad, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  Text([if (u.qrKod.isNotEmpty) u.qrKod, u.miktarYaz(u.miktar)].join(' · '),
                      style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _secilen.remove(u)),
              tooltip: 'Listeden çıkar',
              icon: const Icon(Icons.remove_circle_outline, size: 20, color: AppColors.koyuTuruncu),
            ),
          ],
        ),
      ),
    );
  }

  // Deney adı penceresi; tehlikeli ürün yoksa onaya gerek kalmaz
  Future<void> _adSor() async {
    final onayLazim = lab.tehlikeliler(_secilen).isNotEmpty;
    final kontrol = TextEditingController(text: _ad);
    final ad = await altPencere<String>(
      context,
      'Deneye ad ver',
      (context) => ListenableBuilder(
        listenable: kontrol,
        builder: (context, _) {
          final yazilan = kontrol.text.trim();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Bu ad deney kayıtlarında ve kütüphanede görünecek.',
                  style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
              const SizedBox(height: 12),
              const AlanEtiketi('Deney adı'),
              const SizedBox(height: 4),
              TextField(
                controller: kontrol,
                autofocus: true,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                onSubmitted: (_) {
                  if (yazilan.isNotEmpty) Navigator.pop(context, yazilan);
                },
                decoration: girdiStili('Örn. Asit–Baz Titrasyonu').copyWith(counterText: ''),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.vurguYesil),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        onayLazim
                            ? 'Devam ettiğinde ürünler kontrol edilir ve yönetici onayına gönderilir.'
                            : 'Tehlikeli madde yok, deney hemen başlar.',
                        style: const TextStyle(fontSize: 12, color: AppColors.griYazi),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.girdiZemin,
                        foregroundColor: AppColors.koyuYesil,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Vazgeç', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: AnaButon(onayLazim ? 'Onaya gönder' : 'Deneyi başlat',
                        ikon: Icons.arrow_forward,
                        dokun: yazilan.isEmpty ? null : () => Navigator.pop(context, yazilan)),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    _ad = kontrol.text;
    if (ad == null || !mounted) return;

    final deney = lab.deneyOlustur(ad, _secilen);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => deney.durum == DeneyDurumu.onayBekliyor ? YoneticiOnayi(deney) : DeneyBilgileri(deney),
      ),
    );
  }
}
