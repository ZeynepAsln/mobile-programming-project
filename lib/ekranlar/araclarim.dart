import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/kullanicilar.dart';
import 'package:lab_app/ekranlar/loglar.dart';
import 'package:lab_app/ekranlar/notlarim.dart';
import 'package:lab_app/ekranlar/qr_uret.dart';
import 'package:lab_app/ekranlar/takvim.dart';
import 'package:lab_app/ekranlar/urun_ekle.dart';

class Araclarim extends StatelessWidget {
  const Araclarim({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: lab,
      builder: (context, _) {
        if (lab.kisiYukleniyor) return const Center(child: CircularProgressIndicator());
        final yonetici = lab.yonetici;

        // Ürün, kullanıcı, QR ve log araçları yalnızca yöneticide görünür
        final kartlar = [
          if (yonetici)
            _aracKarti(
              context,
              ikon: Icons.inventory_2_outlined,
              baslik: 'Ürün Ekle',
              aciklama: 'QR veya NFC okut, şişe bilgilerini kaydet.',
              renk: AppColors.seftali,
              ikonZemini: AppColors.turuncu,
              daireRengi: AppColors.koyuSeftali,
              sayfa: const UrunEkle(),
            ),
          if (yonetici)
            _aracKarti(
              context,
              ikon: Icons.person_add_alt,
              baslik: 'Kullanıcı Ekle',
              aciklama: 'Öğretmen hesabı, yetki ve şifre işlemleri.',
              renk: AppColors.naneYesili,
              ikonZemini: const Color(0xFFBFE3D9),
              daireRengi: const Color(0xFFCDEADF),
              sayfa: const Kullanicilar(),
            ),
          _aracKarti(
            context,
            ikon: Icons.edit_note,
            baslik: 'Notlarım',
            aciklama: 'Kişisel notların ve yapılacaklarını düzenle.',
            kareliKagit: true,
            sayfa: const Notlarim(),
          ),
          if (yonetici)
            _aracKarti(
              context,
              ikon: Icons.qr_code_2,
              baslik: 'QR Üret',
              aciklama: "Boş şişe QR'larını toplu üret ve PDF al.",
              sayfa: const QrUret(),
            ),
          if (yonetici)
            _aracKarti(
              context,
              ikon: Icons.receipt_long_outlined,
              baslik: 'Loglar',
              aciklama: 'İşlem geçmişini kullanıcı ve tarihe göre incele.',
              sayfa: const Loglar(),
            ),
          _aracKarti(
            context,
            ikon: Icons.calendar_month_outlined,
            baslik: 'Takvim',
            aciklama: 'Deneylerini ve planlarını gün gün gör.',
            sayfa: const Takvim(),
          ),
        ];

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            _baslik(lab.rol, yonetici),
            const SizedBox(height: 16),
            // İki sütun; aynı satırdaki kartlar eşit boyda
            for (var i = 0; i < kartlar.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: kartlar[i]),
                      const SizedBox(width: 12),
                      Expanded(child: i + 1 < kartlar.length ? kartlar[i + 1] : const SizedBox()),
                    ],
                  ),
                ),
              ),
            _profilKarti(context, lab.kisi),
          ],
        );
      },
    );
  }

  // Başlık ve sağda rol rozeti
  Widget _baslik(String rol, bool yonetici) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Araçlarım', style: TextStyle(fontSize: 28, color: AppColors.koyuYesil)),
              SizedBox(height: 2),
              Text('Yönetim ve kişisel araçların', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
            ],
          ),
        ),
        if (rol.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  yonetici ? Icons.verified_user_outlined : Icons.person_outline,
                  size: 16,
                  color: AppColors.vurguYesil,
                ),
                const SizedBox(width: 6),
                Text(
                  rol,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.vurguYesil),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Bir araç kartı: simge, ok, başlık, açıklama ve köşede süs dairesi
  Widget _aracKarti(
    BuildContext context, {
    required IconData ikon,
    required String baslik,
    required String aciklama,
    required Widget sayfa,
    Color renk = Colors.white,
    Color ikonZemini = AppColors.naneYesili,
    Color daireRengi = AppColors.naneYesili,
    bool kareliKagit = false,
  }) {
    return Material(
      color: renk,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => sayfaAc(context, sayfa),
        child: CustomPaint(
          painter: kareliKagit ? KareliKagit() : null,
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -8,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: daireRengi, shape: BoxShape.circle),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(color: ikonZemini, borderRadius: BorderRadius.circular(14)),
                          child: Icon(ikon, size: 22, color: AppColors.koyuYesil),
                        ),
                        const Spacer(),
                        const Icon(Icons.north_east, size: 18, color: AppColors.griYazi),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      baslik,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil),
                    ),
                    const SizedBox(height: 4),
                    Text(aciklama, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Ad, rol, numara ve çıkış butonu (Figma'da yok; çıkış için buraya eklendi)
  Widget _profilKarti(BuildContext context, Map<String, dynamic>? k) {
    final ad = '${k?['ad'] ?? ''}';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
        leading: CircleAvatar(
          backgroundColor: AppColors.turuncu,
          child: Text(ad.isNotEmpty ? ad[0] : '?', style: const TextStyle(color: AppColors.koyuYesil)),
        ),
        title: Text(
          k == null ? 'Kullanıcı bilgisi bulunamadı' : '$ad ${k['soyad'] ?? ''}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.koyuYesil),
        ),
        subtitle: k == null
            ? null
            : Text(
                '${k['rol'] ?? ''} · No: ${k['no']}',
                style: const TextStyle(fontSize: 12, color: AppColors.griYazi),
              ),
        trailing: TextButton.icon(
          onPressed: () => _cikisYap(context),
          style: TextButton.styleFrom(foregroundColor: AppColors.uyari),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Çıkış'),
        ),
      ),
    );
  }

  Future<void> _cikisYap(BuildContext context) async {
    await KullaniciServisi().cikisYap();
    // Giriş yapmadan (geçici kısayolla) açıldıysa giriş ekranına geri dön
    if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
