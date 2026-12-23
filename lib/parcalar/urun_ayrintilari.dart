import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/urun.dart';

// Ürünün bütün bilgileri, iki sütun (Figma'daki "Ürün Ayrıntısı").
// Envanter'de açılan kartta ve QR okutunca çıkan pencerede kullanılır.
class UrunAyrintilari extends StatelessWidget {
  final Urun u;
  const UrunAyrintilari(this.u, {super.key});

  @override
  Widget build(BuildContext context) {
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

    return Column(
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
}
