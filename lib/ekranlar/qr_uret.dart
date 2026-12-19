import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Boş şişeler için toplu QR etiketi üretir ve A4 PDF olarak verir.
// Her şey telefonda hazırlanır, internet servisi kullanılmaz.
// Figma'da tasarımı yok, genel temaya göre hazırlandı.
class QrUret extends StatefulWidget {
  const QrUret({super.key});

  @override
  State<QrUret> createState() => _QrUretState();
}

class _QrUretState extends State<QrUret> {
  static const _enFazla = 120;

  final _adet = TextEditingController(text: '12');
  List<String> _kodlar = []; // son üretilen etiketler
  bool _pdfHazirlaniyor = false;

  int get _sayi => int.tryParse(_adet.text) ?? 0;

  @override
  void dispose() {
    _adet.dispose();
    super.dispose();
  }

  void _ayarla(int sayi) => setState(() => _adet.text = '${sayi.clamp(1, _enFazla)}');

  void _uret() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _kodlar = lab.etiketUret(_sayi));
  }

  Future<void> _pdfAl() async {
    setState(() => _pdfHazirlaniyor = true);
    try {
      final dosya = await etiketPdfi(_kodlar);
      await Printing.sharePdf(bytes: dosya, filename: 'laby-etiketler.pdf');
      lab.logEkle('QR', '${_kodlar.length} etiketlik PDF alındı.');
    } catch (_) {
      if (mounted) mesajGoster(context, 'PDF hazırlanamadı, tekrar dene.');
    }
    if (mounted) setState(() => _pdfHazirlaniyor = false);
  }

  @override
  Widget build(BuildContext context) {
    final gecerli = _sayi >= 1 && _sayi <= _enFazla;
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 3),
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            const SayfaBasligi(baslik: 'QR Üret', altBaslik: 'Boş şişeler için etiket hazırla', geri: true),
            const SizedBox(height: 16),
            Kart(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Kaç etiket?',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _adimButonu(Icons.remove, 'Azalt', () => _ayarla(_sayi - 1)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _adet,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontSize: 18, color: AppColors.koyuYesil),
                          decoration: girdiStili('0'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _adimButonu(Icons.add, 'Artır', () => _ayarla(_sayi + 1)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final s in const [12, 24, 48]) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _ayarla(s),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _sayi == s ? AppColors.naneYesili : null,
                              foregroundColor: _sayi == s ? AppColors.vurguYesil : AppColors.griYazi,
                              side: BorderSide(color: _sayi == s ? AppColors.vurguYesil : AppColors.kenar),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('$s'),
                          ),
                        ),
                        if (s != 48) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  if (!gecerli) ...[
                    const SizedBox(height: 8),
                    const Text('1 ile $_enFazla arasında bir sayı gir.',
                        style: TextStyle(fontSize: 12, color: AppColors.uyari)),
                  ],
                  const SizedBox(height: 14),
                  AnaButon('Etiketleri üret', ikon: Icons.qr_code_2, dokun: gecerli ? _uret : null),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_kodlar.isEmpty)
              const BosBilgi(Icons.qr_code_2, 'Ürettiğin etiketler burada görünecek.')
            else ...[
              Row(
                children: [
                  const Expanded(
                    child: Text('Önizleme',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                  ),
                  Rozet('${_kodlar.length} etiket'),
                ],
              ),
              const SizedBox(height: 10),
              AnaButon(_pdfHazirlaniyor ? 'PDF hazırlanıyor...' : 'PDF al (A4)',
                  ikon: Icons.picture_as_pdf_outlined, dokun: _pdfHazirlaniyor ? null : _pdfAl),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.82,
                children: [for (final kod in _kodlar) _etiket(kod)],
              ),
              const SizedBox(height: 10),
              const Text('Etiketi şişeye yapıştır, sonra Ürün Ekle ekranında okutup ürüne bağla.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _adimButonu(IconData ikon, String aciklama, VoidCallback dokun) {
    return IconButton(
      onPressed: dokun,
      tooltip: aciklama,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.girdiZemin,
        fixedSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: Icon(ikon, size: 20, color: AppColors.vurguYesil),
    );
  }

  Widget _etiket(String kod) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Expanded(child: BarcodeWidget(barcode: Barcode.qrCode(), data: kod, color: AppColors.koyuYesil)),
          const SizedBox(height: 6),
          FittedBox(child: Text(kod, style: const TextStyle(fontSize: 12, color: AppColors.koyuYesil))),
        ],
      ),
    );
  }
}

// Yazdırılabilir A4 etiket sayfası: 4 sütun, gerektiği kadar sayfa
Future<Uint8List> etiketPdfi(List<String> kodlar) {
  final belge = pw.Document();
  belge.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(28),
    build: (_) => [
      pw.Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [
          for (final kod in kodlar)
            pw.Container(
              width: 127,
              height: 121,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.5)),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: kod, width: 84, height: 84),
                  pw.SizedBox(height: 6),
                  pw.Text(kod, style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
        ],
      ),
    ],
  ));
  return belge.save();
}
