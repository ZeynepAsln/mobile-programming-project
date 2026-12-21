import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/urun_ekle.dart';
import 'package:lab_app/ekranlar/kullanici_ekle.dart';

class Araclarim extends StatefulWidget {
  const Araclarim({super.key});

  @override
  State<Araclarim> createState() => _AraclarimState();
}

class _AraclarimState extends State<Araclarim> {
  final _servis = KullaniciServisi();
  late final Future<Map<String, dynamic>?> _kullanici = _servis.mevcutKullanici();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _kullanici,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final k = snapshot.data;
        final yonetici = k?['rol'] == 'Yönetici';

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Araçlarım',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            const SizedBox(height: 4),
            const Text('Laboratuvar işlerin için kısayollar', style: TextStyle(color: AppColors.griYazi)),
            const SizedBox(height: 16),
            _profilKarti(k),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                _aracKarti(Icons.science_outlined, 'Ürün Ekle', 'Envantere yeni kimyasal ekle', AppColors.seftali,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UrunEkle()))),
                if (yonetici)
                  _aracKarti(Icons.person_add_alt, 'Kullanıcı Ekle', 'Yeni hesap tanımla, geçici kod ver',
                      AppColors.naneYesili, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KullaniciEkle()))),
                _aracKarti(Icons.edit_note, 'Notlarım', 'Kişisel notların ve yapılacakların', Colors.white,
                    () => _yakinda()),
                _aracKarti(Icons.qr_code_2, 'QR Üret', 'Boş şişeler için QR etiketleri', Colors.white,
                    () => _yakinda()),
                _aracKarti(Icons.receipt_long, 'Loglar', 'İşlem geçmişini incele', Colors.white,
                    () => _yakinda()),
                _aracKarti(Icons.calendar_month_outlined, 'Takvim', 'Deney takvimin', Colors.white,
                    () => _yakinda()),
              ],
            ),
          ],
        );
      },
    );
  }

  // Ad, rol, numara ve çıkış butonu
  Widget _profilKarti(Map<String, dynamic>? k) {
    if (k == null) {
      return const Text('Kullanıcı bilgisi bulunamadı.', style: TextStyle(color: AppColors.griYazi));
    }
    final ad = '${k['ad'] ?? ''}';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.turuncu,
          child: Text(ad.isNotEmpty ? ad[0] : '?', style: const TextStyle(color: Colors.white)),
        ),
        title: Text('$ad ${k['soyad'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${k['rol'] ?? ''} · No: ${k['no']}'),
        trailing: TextButton.icon(
          onPressed: () => _servis.cikisYap(),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Çıkış'),
        ),
      ),
    );
  }

  // Bir araç kartı: simge, ok, başlık, kısa açıklama
  Widget _aracKarti(IconData ikon, String baslik, String aciklama, Color renk, VoidCallback dokun) {
    return Material(
      color: renk,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: dokun,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.arkaPlan,
                    child: Icon(ikon, size: 18, color: AppColors.koyuYesil),
                  ),
                  const Spacer(),
                  const Icon(Icons.north_east, size: 16, color: AppColors.griYazi),
                ],
              ),
              const Spacer(),
              Text(baslik, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
              const SizedBox(height: 2),
              Text(aciklama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
        ),
      ),
    );
  }

  void _yakinda([String mesaj = 'Bu araç sonraki sürümde eklenecek.']) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }
}