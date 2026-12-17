import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';

// Boş şişe etiketini okutma sayfası (Figma: "QR / NFC Okut").
// Şimdilik yalnızca arayüz: gerçek kamera/NFC yok, okuma alanına dokununca
// örnek bir kod okunmuş gibi Ürün Ekle'ye geri döner.
class EtiketOkut extends StatefulWidget {
  const EtiketOkut({super.key});

  @override
  State<EtiketOkut> createState() => _EtiketOkutState();
}

class _EtiketOkutState extends State<EtiketOkut> {
  static const _ornekKod = 'LBY-00427';

  bool _qrModu = true; // false = NFC

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.arkaPlan,
        scrolledUnderElevation: 0,
        toolbarHeight: 84,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('QR / NFC Okut',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            SizedBox(height: 2),
            Text('Boş şişe etiketini bağla', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                _ustSatir(),
                const SizedBox(height: 12),
                _okumaAlani(),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'İstersen üstteki düğmeyle NFC ve QR arasında geçiş yapabilirsin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.griYazi),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              Text(_qrModu ? 'QR ile okut' : 'NFC ile okut',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
              const SizedBox(height: 2),
              Text(_qrModu ? 'Kamera açık' : 'Tarayıcı hazır',
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: () => setState(() => _qrModu = !_qrModu),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.girdiZemin,
            foregroundColor: AppColors.koyuYesil,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: _qrModu ? _nfcIkonu(20, AppColors.koyuYesil) : const Icon(Icons.qr_code_scanner, size: 20),
          label: Text(_qrModu ? 'NFC ile tara' : 'QR ile tara'),
        ),
      ],
    );
  }

  Widget _okumaAlani() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 270),
      child: Material(
        color: _qrModu ? AppColors.koyuYesil : AppColors.naneYesili,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pop(context, _ornekKod),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 270),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _qrModu ? _qrIcerigi() : _nfcIcerigi(),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _qrIcerigi() {
    return [
      // Kamera çerçevesi ve tarama çizgisi
      Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.naneYesili, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.crop_free, size: 18, color: Colors.white),
            Container(width: 118, height: 2, color: AppColors.turuncu),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const Text('QR kodunu kareye hizala',
          textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
      const SizedBox(height: 6),
      const Text('Kamera yalnızca boş şişe etiketini okuyacak.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.naneYesili)),
    ];
  }

  List<Widget> _nfcIcerigi() {
    return [
      // İç içe halkalar
      _halka(120, _halka(102, Container(
        width: 84,
        height: 84,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: Color(0xFFCBE8DF), shape: BoxShape.circle),
        child: _nfcIkonu(24, AppColors.vurguYesil),
      ))),
      const SizedBox(height: 16),
      const Text('Boş şişe etiketini yaklaştır',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
      const SizedBox(height: 6),
      const Text('Kod okunduğunda ürün formuna bağlanır.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
    ];
  }

  Widget _halka(double boyut, Widget icerik) {
    return Container(
      width: boyut,
      height: boyut,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFB5DCD1)),
      ),
      child: icerik,
    );
  }

  // Yana dönük dalga simgesi
  Widget _nfcIkonu(double boyut, Color renk) {
    return RotatedBox(quarterTurns: 1, child: Icon(Icons.wifi, size: boyut, color: renk));
  }
}
