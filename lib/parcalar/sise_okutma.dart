import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/ekranlar/urun_ekle.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Deney Ekle ve Malzeme Ekle'nin ortak işi: şişeyi okutmak veya adıyla bulmak,
// sonra güvenlik kurallarını (SKT, dolap, stok) uygulamak.

// Okunan QR'ın ürünü; ürün bulunamazsa sebebini gösterir ve null döner
Urun? koddanUrun(BuildContext context, String ham) {
  final kod = etiketKoduCoz(ham);
  if (kod == null) {
    mesajGoster(context, 'Bu QR bir Labby şişe etiketi değil.');
    return null;
  }
  if (!lab.urunlerHazir) {
    mesajGoster(context, 'Envanter henüz yüklenmedi, birazdan tekrar okut.');
    return null;
  }
  final u = lab.kodlaBul(kod);
  if (u != null) return u;

  // Boş etiket: ürünü yalnızca yönetici kaydedebilir
  if (lab.yonetici) {
    mesajGoster(context, '$kod henüz bir ürüne bağlı değil.',
        eylem: 'Ürün ekle', dokun: () => sayfaAc(context, UrunEkle(etiketKodu: kod)));
  } else {
    mesajGoster(context, '$kod henüz bir ürüne bağlı değil, yöneticiye haber ver.');
  }
  return null;
}

// Ürün eklenebiliyorsa true döner; eklenemiyorsa sebebini gösterir
bool urunUygunMu(BuildContext context, Urun u, Set<String> eklenenler) {
  if (eklenenler.contains(u.id)) {
    mesajGoster(context, '${u.ad} zaten listede.');
    return false;
  }
  final engel = lab.eklemeEngeli(u);
  if (engel == null) return true;

  lab.logEkle('Stok', 'Engellendi: $engel');
  // Depodaki ürün için öğretmen buradan aktarım isteyebilir
  final aktarilabilir = u.depoda && !u.sktGecti && !lab.aktarimIstenen.contains(u.id);
  if (aktarilabilir && lab.yonetici) {
    mesajGoster(context, engel, eylem: 'Aktar', dokun: () => lab.aktifDolabaAl(u));
  } else if (aktarilabilir) {
    mesajGoster(context, engel, eylem: 'Aktarım iste', dokun: () => lab.aktarimIste(u));
  } else {
    mesajGoster(context, engel);
  }
  return false;
}

// "İsimle ekle" penceresi; seçilen ürünü döner
Future<Urun?> isimleSec(BuildContext context, Set<String> eklenenler) {
  var arama = '';
  return altPencere<Urun>(
    context,
    'İsimle ekle',
    (context) => StatefulBuilder(
      builder: (context, yenile) {
        final sonuclar = lab.urunler
            .where((u) =>
                !eklenenler.contains(u.id) &&
                [u.ad, u.formul, u.casNo, u.qrKod].any((a) => aramaMetni(a).contains(arama)))
            .toList()
          ..sort((a, b) => aramaMetni(a.ad).compareTo(aramaMetni(b.ad)));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              onChanged: (v) => yenile(() => arama = aramaMetni(v)),
              decoration: girdiStili('Ürün, formül, CAS veya QR ara', onEk: const Icon(Icons.search, size: 20)),
            ),
            const SizedBox(height: 10),
            if (sonuclar.isEmpty) const BosBilgi(Icons.search_off, 'Uygun ürün bulunamadı.'),
            for (final u in sonuclar) _satir(context, u),
          ],
        );
      },
    ),
  );
}

Widget _satir(BuildContext context, Urun u) {
  final engelli = lab.eklemeEngeli(u) != null;
  final durum = u.sktGecti ? 'SKT geçti' : (u.depoda ? 'Depo Dolap' : (u.miktar <= 0 ? 'Stok yok' : null));
  return ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => Navigator.pop(context, u),
    leading: Opacity(opacity: engelli ? 0.5 : 1, child: KimyasalIkonu(u.tehlike)),
    title: Text(u.ad,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: engelli ? AppColors.griYazi : AppColors.koyuYesil)),
    subtitle: Text([if (u.qrKod.isNotEmpty) u.qrKod, u.miktarYaz(u.miktar)].join(' · '),
        style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
    trailing: durum == null
        ? const Icon(Icons.add_circle_outline, size: 20, color: AppColors.vurguYesil)
        : Rozet(durum, ikon: Icons.block, renk: AppColors.uyari, zemin: AppColors.seftali),
  );
}
