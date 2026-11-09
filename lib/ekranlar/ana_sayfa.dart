import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  // Sahte veriler (sonra Firebase'den gelecek)
  final String kullaniciAdi = 'Elif';
  final List<Yapilacak> yapilacaklar = [
    Yapilacak('Titrasyon notlarını tamamla'),
    Yapilacak('pH metreyi kontrol et', tamam: true),
  ];

  static const _gunler = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
  static const _aylar = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ustBaslik(),
        const SizedBox(height: 16),
        _haftaSeridi(),
        const SizedBox(height: 16),
        _aktifDeneyKarti(),
        const SizedBox(height: 16),
        _yapilacaklarKarti(),
        const SizedBox(height: 24),
        _sonDeneyler(),
      ],
    );
  }

  // "Merhaba, Elif" + tarih + bildirim + profil
  Widget _ustBaslik() {
    final bugun = DateTime.now();
    final tarih = '${bugun.day} ${_aylar[bugun.month - 1]} ${_gunler[bugun.weekday - 1]}';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, $kullaniciAdi',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.koyuYesil),
              ),
              const SizedBox(height: 4),
              Text(tarih, style: const TextStyle(color: AppColors.griYazi)),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none, color: AppColors.koyuYesil),
        ),
        CircleAvatar(
          backgroundColor: AppColors.turuncu,
          child: Text(kullaniciAdi[0], style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  // Haftanın günleri, bugün turuncu
  Widget _haftaSeridi() {
    const kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final bugun = DateTime.now();
    final pazartesi = bugun.subtract(Duration(days: bugun.weekday - 1));
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final gun = pazartesi.add(Duration(days: i));
          final secili = gun.day == bugun.day;
          return Container(
            width: 40,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: secili ? AppColors.turuncu : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(kisaGunler[i],
                    style: TextStyle(fontSize: 12, color: secili ? Colors.white : AppColors.griYazi)),
                const SizedBox(height: 4),
                Text('${gun.day}',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: secili ? Colors.white : AppColors.koyuYesil)),
              ],
            ),
          );
        }),
      ),
    );
  }

  // Devam eden deney kartı
  Widget _aktifDeneyKarti() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, size: 16, color: AppColors.koyuYesil),
              const SizedBox(width: 6),
              const Text('AKTİF DENEY',
                  style: TextStyle(fontSize: 12, letterSpacing: 1, color: AppColors.koyuYesil)),
              const Spacer(),
              _etiket('Devam ediyor', AppColors.naneYesili),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Asit–Baz Titrasyonu',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
          const SizedBox(height: 4),
          const Text('Deney bilgilerini ve ölçümlerini kaydetmeye devam edebilirsin.',
              style: TextStyle(color: AppColors.griYazi)),
          const SizedBox(height: 12),
          Row(
            children: [
              _bilgiCipi(Icons.science, '3 kimyasal'),
              const SizedBox(width: 8),
              _bilgiCipi(Icons.schedule, 'Başlangıç 10:24'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.koyuYesil,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Deneye devam et'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.koyuYesil,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Deneyi bitir'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

    // Şeftali renkli yapılacaklar kartı
  Widget _yapilacaklarKarti() {
    return Material(
      color: AppColors.seftali,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Yapılacaklarım',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                ),
                IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.add)),
              ],
            ),
            for (final is_ in yapilacaklar)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.koyuYesil,
                value: is_.tamam,
                onChanged: (deger) => setState(() => is_.tamam = deger ?? false),
                title: Text(
                  is_.metin,
                  style: TextStyle(
                    color: AppColors.koyuYesil,
                    decoration: is_.tamam ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

    // Son deneyler listesi
  Widget _sonDeneyler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Son deneylerim',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            ),
            TextButton(onPressed: () {}, child: const Text('Tümünü gör')),
          ],
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: const ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.turuncu,
              child: Icon(Icons.local_fire_department, color: Colors.white),
            ),
            title: Text('Alev Testi', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('Dün · 4 kimyasal · Tamamlandı'),
            trailing: Icon(Icons.chevron_right),
          ),
        ),
      ],
    );
  }

  // Küçük yardımcı parçalar
  Widget _etiket(String yazi, Color renk) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: renk, borderRadius: BorderRadius.circular(20)),
      child: Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.koyuYesil)),
    );
  }

  Widget _bilgiCipi(IconData ikon, String yazi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.arkaPlan, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: AppColors.griYazi),
          const SizedBox(width: 4),
          Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        ],
      ),
    );
  }
}

// Bir yapılacak iş: metni ve tamamlanıp tamamlanmadığı
class Yapilacak {
  final String metin;
  bool tamam;
  Yapilacak(this.metin, {this.tamam = false});
}