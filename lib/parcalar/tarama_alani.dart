import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:lab_app/renkler.dart';

// Kamerayla QR okuma kartı.
// Deney Ekle, Malzeme Ekle ve QR Okut ekranları ortak kullanır.
class TaramaAlani extends StatefulWidget {
  final String baslik; // "QR ile ürün ekle"
  final String yazi; // başlığın altındaki yönlendirme
  final ValueChanged<String> okundu; // QR'ın içindeki yazıyla çağrılır

  const TaramaAlani({super.key, required this.baslik, required this.yazi, required this.okundu});

  @override
  State<TaramaAlani> createState() => _TaramaAlaniState();
}

class _TaramaAlaniState extends State<TaramaAlani> {
  // Kamera aynı QR'ı saniyede birkaç kez okur. QR görüntüden bu kadar süre
  // çıkmadan aynı kod yeniden "okundu" sayılmaz.
  static const _tekrarArasi = Duration(seconds: 2);

  String? _sonKod;
  DateTime _sonGorulme = DateTime(0);
  bool _sayfaAcik = true;
  bool _birdenFazla = false; // görüntüde birden fazla QR var
  int _deneme = 0; // "Tekrar dene" kamerayı baştan açar

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Üstüne pencere veya başka sayfa açılınca kamera kapanır
    _sayfaAcik = ModalRoute.isCurrentOf(context) ?? true;
  }

  void _algilandi(BarcodeCapture goruntu) {
    if (!mounted || !_sayfaAcik) return;
    final kodlar = {
      for (final b in goruntu.barcodes)
        if (b.format == BarcodeFormat.qrCode && (b.rawValue ?? '').isNotEmpty) b.rawValue!,
    };
    if (kodlar.isEmpty) return;
    // Yan yana etiketlerde yanlış şişeyi seçmemek için tek QR beklenir
    if (_birdenFazla != kodlar.length > 1) setState(() => _birdenFazla = kodlar.length > 1);
    if (_birdenFazla) return;

    final kod = kodlar.first;
    final simdi = DateTime.now();
    final ayniOkuma = kod == _sonKod && simdi.difference(_sonGorulme) < _tekrarArasi;
    _sonKod = kod;
    _sonGorulme = simdi;
    if (ayniOkuma) return;
    HapticFeedback.mediumImpact();
    widget.okundu(kod);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.baslik,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  const SizedBox(height: 2),
                  Text(_birdenFazla ? 'Birden fazla QR görünüyor, yalnızca birini göster.' : widget.yazi,
                      style: TextStyle(fontSize: 12, color: _birdenFazla ? AppColors.uyari : AppColors.griYazi)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.qr_code_scanner, size: 24, color: AppColors.koyuYesil),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox.square(
            dimension: 240,
            child: ColoredBox(
              color: AppColors.koyuYesil,
              child: _sayfaAcik
                  ? MobileScanner(
                      key: ValueKey(_deneme),
                      onDetect: _algilandi,
                      placeholderBuilder: (_) =>
                          const Center(child: CircularProgressIndicator(color: AppColors.naneYesili)),
                      errorBuilder: (_, hata) => _kameraHatasi(hata),
                      overlayBuilder: (_, _) => _cerceve(),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  // Kamera görüntüsünün üstündeki çerçeve ve çizgi
  Widget _cerceve() {
    return Container(
      width: 160,
      height: 160,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.naneYesili, width: 2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(width: 124, height: 2, color: AppColors.turuncu),
    );
  }

  Widget _kameraHatasi(MobileScannerException hata) {
    final izinYok = hata.errorCode == MobileScannerErrorCode.permissionDenied;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.no_photography_outlined, size: 28, color: AppColors.naneYesili),
          const SizedBox(height: 10),
          Text(
            izinYok ? 'Kamera izni verilmedi. İzni telefonun ayarlarından açabilirsin.' : 'Kamera açılamadı.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
          TextButton(
            onPressed: () => setState(() => _deneme++),
            child: const Text('Tekrar dene', style: TextStyle(color: AppColors.turuncu)),
          ),
        ],
      ),
    );
  }
}
