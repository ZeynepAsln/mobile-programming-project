import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';

// NFC / QR okuma kartının üst kısmı ve okuma alanı.
// Deney Ekle, Malzeme Ekle ve QR/NFC Okut ekranları ortak kullanır.
// Gerçek kamera/NFC henüz bağlı değil: okuma alanına dokunmak "okundu" sayılır.
class TaramaAlani extends StatelessWidget {
  final bool qrModu; // false = NFC
  final String islem; // "ürün ekle" -> "NFC ile ürün ekle"
  final String nfcDurumu; // NFC modunda başlığın altındaki yazı
  final String nfcBaslik;
  final String nfcAciklama;
  final String? qrBaslik; // kamera alanının altındaki kalın yazı (isteğe bağlı)
  final String qrYazisi; // kamera alanının altındaki yazı
  final bool araniyor; // okunan şişe envanterde aranıyor
  final VoidCallback modDegistir;
  final VoidCallback okut;

  const TaramaAlani({
    super.key,
    required this.qrModu,
    required this.islem,
    this.nfcDurumu = 'Tarayıcı hazır',
    required this.nfcBaslik,
    required this.nfcAciklama,
    this.qrBaslik,
    required this.qrYazisi,
    this.araniyor = false,
    required this.modDegistir,
    required this.okut,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ustSatir(),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Semantics(
            button: true,
            label: 'Şişe okut',
            child: Material(
              color: qrModu ? AppColors.koyuYesil : AppColors.naneYesili,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: araniyor ? null : okut,
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: araniyor
                      ? _nfc(
                          ikon: const Icon(Icons.search, size: 22, color: AppColors.koyuTuruncu),
                          daire: AppColors.seftali,
                          halka: AppColors.turuncu,
                          baslik: 'Ürün aranıyor...',
                          aciklama: 'Şişe kaydı envanterde kontrol ediliyor.',
                          koyu: qrModu,
                        )
                      : qrModu
                          ? _qr()
                          : _nfc(
                              ikon: const NfcIkonu(22, AppColors.vurguYesil),
                              daire: const Color(0xFFCBE8DF),
                              halka: const Color(0xFFB5DCD1),
                              baslik: nfcBaslik,
                              aciklama: nfcAciklama,
                            ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Başlık, durum ve diğer yönteme geçiş butonu
  Widget _ustSatir() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${qrModu ? 'QR' : 'NFC'} ile $islem',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              const SizedBox(height: 2),
              Text(araniyor ? 'Şişe kaydı aranıyor' : (qrModu ? 'Kamera açık' : nfcDurumu),
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: modDegistir,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.girdiZemin,
            foregroundColor: AppColors.koyuYesil,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: qrModu ? const NfcIkonu(20, AppColors.koyuYesil) : const Icon(Icons.qr_code_scanner, size: 20),
          label: Text(qrModu ? 'NFC ile tara' : 'QR ile tara'),
        ),
      ],
    );
  }

  // Kamera görünümü: şişe siluetleri, çerçeve ve tarama çizgisi
  Widget _qr() {
    Widget sise(double aci) => Transform.rotate(
          angle: aci,
          child: Container(
            width: 46,
            height: 148,
            decoration: BoxDecoration(color: const Color(0x33F8C6B0), borderRadius: BorderRadius.circular(14)),
          ),
        );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [sise(-0.14), const SizedBox(width: 40), sise(0.14)],
              ),
              Container(
                width: 146,
                height: 146,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.naneYesili, width: 1.5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.crop_free, size: 18, color: Colors.white),
              ),
              Container(width: 112, height: 2, color: AppColors.turuncu),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (qrBaslik != null) ...[
          Text(qrBaslik!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
          const SizedBox(height: 4),
        ],
        Text(qrYazisi,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.naneYesili)),
      ],
    );
  }

  // İç içe halkalar ve altında açıklama
  Widget _nfc({
    required Widget ikon,
    required Color daire,
    required Color halka,
    required String baslik,
    required String aciklama,
    bool koyu = false,
  }) {
    Widget cember(double boyut, Color renk, Widget ic) => Container(
          width: boyut,
          height: boyut,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: renk)),
          child: ic,
        );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        cember(
          118,
          const Color(0xFFB5DCD1),
          cember(
            102,
            halka,
            Container(
              width: 82,
              height: 82,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: daire, shape: BoxShape.circle),
              child: ikon,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(baslik,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: koyu ? Colors.white : AppColors.koyuYesil)),
        const SizedBox(height: 6),
        Text(aciklama,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: koyu ? AppColors.naneYesili : AppColors.griYazi)),
      ],
    );
  }
}

// Yana dönük dalga simgesi
class NfcIkonu extends StatelessWidget {
  final double boyut;
  final Color renk;
  const NfcIkonu(this.boyut, this.renk, {super.key});

  @override
  Widget build(BuildContext context) =>
      RotatedBox(quarterTurns: 1, child: Icon(Icons.wifi, size: boyut, color: renk));
}
