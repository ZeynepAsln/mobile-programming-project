import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// İşlem geçmişi: kullanıcıya, türe ve tarihe göre süzülür, güne göre gruplanır.
// Figma'da tasarımı yok, genel temaya göre hazırlandı.
class Loglar extends StatefulWidget {
  const Loglar({super.key});

  @override
  State<Loglar> createState() => _LoglarState();
}

class _LoglarState extends State<Loglar> {
  String? _kullanici;
  String? _tur;
  DateTimeRange? _tarih;

  bool get _filtreVar => _kullanici != null || _tur != null || _tarih != null;

  bool _uyuyor(LogKaydi l) {
    final t = _tarih;
    return (_kullanici == null || l.kullanici == _kullanici) &&
        (_tur == null || l.tur == _tur) &&
        (t == null ||
            (!l.zaman.isBefore(t.start) &&
                l.zaman.isBefore(DateTime(t.end.year, t.end.month, t.end.day + 1)))); // son gün dahil
  }

  Future<void> _tarihSec() async {
    final bugun = DateTime.now();
    final secilen = await showDateRangePicker(
      context: context,
      firstDate: DateTime(bugun.year - 2),
      lastDate: bugun,
      initialDateRange: _tarih,
      helpText: 'Tarih aralığı seç',
      cancelText: 'Vazgeç',
      confirmText: 'Tamam',
      saveText: 'Uygula',
    );
    if (secilen != null) setState(() => _tarih = secilen);
  }

  static const _ikonlar = {
    'Deney': Icons.science_outlined,
    'Onay': Icons.verified_user_outlined,
    'Stok': Icons.inventory_2_outlined,
    'Ürün': Icons.add_box_outlined,
    'Kullanıcı': Icons.person_outline,
    'QR': Icons.qr_code_2,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 3),
      body: ListenableBuilder(
        listenable: lab,
        builder: (context, _) {
          final liste = lab.loglar.where(_uyuyor).toList();
          final kisiler = {for (final l in lab.loglar) l.kullanici}.toList()..sort();
          final t = _tarih;
          return ListView(
            padding: EdgeInsets.fromLTRB(
                16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              SayfaBasligi(
                baslik: 'Loglar',
                altBaslik: 'Laboratuvardaki işlem geçmişi',
                geri: true,
                sag: Rozet('${liste.length} kayıt'),
              ),
              const SizedBox(height: 16),
              Kart(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AcilirSecici<String?>(
                            etiket: 'Kullanıcı',
                            deger: _kullanici,
                            secenekler: {null: 'Tümü', for (final k in kisiler) k: k},
                            sec: (v) => setState(() => _kullanici = v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AcilirSecici<String?>(
                            etiket: 'İşlem',
                            deger: _tur,
                            secenekler: {null: 'Tümü', for (final i in _ikonlar.keys) i: i},
                            sec: (v) => setState(() => _tur = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const AlanEtiketi('Tarih'),
                    const SizedBox(height: 4),
                    Material(
                      color: AppColors.girdiZemin,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _tarihSec,
                        child: SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.griYazi),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  t == null
                                      ? 'Tüm tarihler'
                                      : (ayniGun(t.start, t.end)
                                          ? tarihYaz(t.start)
                                          : '${tarihYaz(t.start, yil: false)} – ${tarihYaz(t.end)}'),
                                  style: const TextStyle(fontSize: 14, color: AppColors.koyuYesil),
                                ),
                              ),
                              if (_filtreVar)
                                TextButton(
                                  onPressed: () => setState(() {
                                    _kullanici = null;
                                    _tur = null;
                                    _tarih = null;
                                  }),
                                  style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
                                  child: const Text('Temizle'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < liste.length; i++) ...[
                // Gün değişince yeni başlık
                if (i == 0 || !ayniGun(liste[i].zaman, liste[i - 1].zaman))
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 8),
                    child: Text(gunYaz(liste[i].zaman),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.griYazi)),
                  ),
                _satir(liste[i]),
              ],
              if (liste.isEmpty) const BosBilgi(Icons.search_off, 'Bu filtrelere uygun kayıt yok.'),
            ],
          );
        },
      ),
    );
  }

  Widget _satir(LogKaydi l) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Kart(
        ic: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.naneYesili,
              child: Icon(_ikonlar[l.tur], size: 17, color: AppColors.koyuYesil),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.metin, style: const TextStyle(fontSize: 14, color: AppColors.koyuYesil)),
                  const SizedBox(height: 2),
                  Text('${l.kullanici} · ${l.tur}', style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(saatYaz(l.zaman), style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
          ],
        ),
      ),
    );
  }
}
