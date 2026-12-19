import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Ana Sayfa ve Notlarım'ın ortak yapılacaklar listesi.
// Dokununca işaretlenir; tamamlananın yanında silme butonu çıkar.
class YapilacakListesi extends StatelessWidget {
  const YapilacakListesi({super.key});

  @override
  Widget build(BuildContext context) {
    // Kendi dinler: const olarak kullanıldığı için üstündeki sayfa yenilense de bu yenilenmez
    return ListenableBuilder(
      listenable: lab,
      builder: (context, _) {
        if (lab.yapilacaklar.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Yapılacak işin yok. + ile ekleyebilirsin.',
                style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          );
        }
        return Column(children: [for (final y in lab.yapilacaklar) _satir(y)]);
      },
    );
  }

  void _isaretle(Yapilacak y) {
    y.tamam = !y.tamam;
    lab.degisti();
  }

  Widget _satir(Yapilacak y) {
    return InkWell(
      onTap: () => _isaretle(y),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Checkbox(
            value: y.tamam,
            onChanged: (_) => _isaretle(y),
            activeColor: AppColors.vurguYesil,
            fillColor: y.tamam ? null : const WidgetStatePropertyAll(Colors.white),
            side: const BorderSide(color: AppColors.kenar),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              y.metin,
              style: TextStyle(
                fontSize: 14,
                color: y.tamam ? AppColors.griYazi : AppColors.koyuYesil,
                decoration: y.tamam ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (y.tamam)
            IconButton(
              onPressed: () {
                lab.yapilacaklar.remove(y);
                lab.degisti();
              },
              tooltip: 'Sil',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 16, color: AppColors.griYazi),
            ),
        ],
      ),
    );
  }
}

Future<void> yapilacakEkle(BuildContext context) async {
  var yazi = '';
  final yeni = await altPencere<String>(
    context,
    'Yapılacak ekle',
    (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => yazi = v,
          onSubmitted: (v) => Navigator.pop(context, v),
          decoration: girdiStili('Örn. Büretleri temizle'),
        ),
        const SizedBox(height: 8),
        AnaButon('Ekle', dokun: () => Navigator.pop(context, yazi)),
      ],
    ),
  );
  final metin = yeni?.trim() ?? '';
  if (metin.isEmpty) return;
  lab.yapilacaklar.add(Yapilacak(metin));
  lab.degisti();
}
