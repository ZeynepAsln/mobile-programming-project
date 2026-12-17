import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';

// Henüz yapılmamış sayfaların yerini tutar.
// Asıl sayfa yapılınca bu sayfayı açan satırda yeni sayfanın adı yazılacak.
class Hazirlaniyor extends StatelessWidget {
  final String baslik;
  final IconData ikon;
  const Hazirlaniyor({super.key, required this.baslik, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.arkaPlan,
        scrolledUnderElevation: 0,
        title: Text(baslik,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
      ),
      body: HazirlaniyorIcerik(ikon: ikon),
    );
  }
}

// Sekme içinde de kullanılabilen orta kısım
class HazirlaniyorIcerik extends StatelessWidget {
  final IconData ikon;
  const HazirlaniyorIcerik({super.key, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: AppColors.naneYesili, shape: BoxShape.circle),
              child: Icon(ikon, size: 36, color: AppColors.vurguYesil),
            ),
            const SizedBox(height: 16),
            const Text('Bu sayfa hazırlanıyor',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            const SizedBox(height: 4),
            const Text('Yakında buradan kullanabileceksin.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.griYazi)),
          ],
        ),
      ),
    );
  }
}
