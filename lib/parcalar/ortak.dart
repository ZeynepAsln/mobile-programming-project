import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';

// Birçok ekranda kullanılan küçük parçalar

// Sayfa başlığı: (geri butonu) başlık + alt başlık + sağda isteğe bağlı parça
class SayfaBasligi extends StatelessWidget {
  final String baslik;
  final String altBaslik;
  final bool geri;
  final Widget? sag;
  const SayfaBasligi({super.key, required this.baslik, required this.altBaslik, this.geri = false, this.sag});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (geri) ...[
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            tooltip: 'Geri',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              fixedSize: const Size(46, 46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.arrow_back, size: 20, color: AppColors.koyuYesil),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(baslik, style: const TextStyle(fontSize: 28, height: 1.2, color: AppColors.koyuYesil)),
              const SizedBox(height: 2),
              Text(altBaslik, style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
            ],
          ),
        ),
        if (sag != null) ...[const SizedBox(width: 8), sag!],
      ],
    );
  }
}

// Küçük durum etiketi: simge + yazı (durum yalnızca renkle anlatılmaz)
class Rozet extends StatelessWidget {
  final String yazi;
  final IconData? ikon;
  final Color renk;
  final Color zemin;
  const Rozet(this.yazi, {super.key, this.ikon, this.renk = AppColors.vurguYesil, this.zemin = AppColors.naneYesili});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: zemin, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[Icon(ikon, size: 14, color: renk), const SizedBox(width: 5)],
          Text(yazi, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: renk)),
        ],
      ),
    );
  }
}

// Beyaz, yuvarlak köşeli kart
class Kart extends StatelessWidget {
  final Widget child;
  final EdgeInsets ic;
  final VoidCallback? dokun;
  const Kart({super.key, required this.child, this.ic = const EdgeInsets.all(14), this.dokun});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: dokun,
        child: Padding(padding: ic, child: child),
      ),
    );
  }
}

// Ekran genişliğinde koyu yeşil ana buton; dokun null ise gri ve kapalı
class AnaButon extends StatelessWidget {
  final String yazi;
  final IconData? ikon;
  final VoidCallback? dokun;
  const AnaButon(this.yazi, {super.key, this.ikon, required this.dokun});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: dokun,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.koyuYesil,
        disabledBackgroundColor: const Color(0xFFDEE5E1),
        disabledForegroundColor: AppColors.griYazi,
        minimumSize: const Size.fromHeight(50),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // Dar ekranda yazı bölünmesin, gerekirse küçülsün
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            if (ikon != null) ...[Icon(ikon, size: 20), const SizedBox(width: 8)],
            Text(yazi, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

// Yan yana seçenekler; seçili olan koyu yeşil (Figma: "Hazır deneyler | Geçmiş deneylerim")
class SegmentSecici extends StatelessWidget {
  final List<String> secenekler;
  final int secili;
  final void Function(int) sec;
  final double yukseklik;
  const SegmentSecici({
    super.key,
    required this.secenekler,
    required this.secili,
    required this.sec,
    this.yukseklik = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (var i = 0; i < secenekler.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == secili,
                child: Material(
                  color: i == secili ? AppColors.koyuYesil : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => sec(i),
                    child: SizedBox(
                      height: yukseklik,
                      child: Center(
                        child: Text(
                          secenekler[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: i == secili ? Colors.white : AppColors.griYazi,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Etiketli açılır liste; kapali ise değiştirilemez
class AcilirSecici<T> extends StatelessWidget {
  final String? etiket;
  final T? deger;
  final Map<T, String> secenekler; // değer -> görünen yazı
  final void Function(T?) sec;
  final String ipucu;
  final bool kapali;
  final Color zemin;
  const AcilirSecici({
    super.key,
    this.etiket,
    required this.deger,
    required this.secenekler,
    required this.sec,
    this.ipucu = 'Seç',
    this.kapali = false,
    this.zemin = AppColors.girdiZemin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (etiket != null) ...[AlanEtiketi(etiket!), const SizedBox(height: 4)],
        Container(
          height: 48,
          padding: const EdgeInsets.only(left: 12, right: 8),
          decoration: BoxDecoration(
            color: kapali ? AppColors.girdiZemin : zemin,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.kenar),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: deger,
              isExpanded: true,
              focusColor: Colors.transparent,
              hint: Text(ipucu, style: const TextStyle(fontSize: 14, color: AppColors.griYazi)),
              icon: const Icon(Icons.expand_more, size: 18, color: AppColors.griYazi),
              style: const TextStyle(fontSize: 14, color: AppColors.koyuYesil),
              items: [
                for (final s in secenekler.entries)
                  DropdownMenuItem(value: s.key, child: Text(s.value, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: kapali ? null : sec,
            ),
          ),
        ),
      ],
    );
  }
}

class AlanEtiketi extends StatelessWidget {
  final String yazi;
  const AlanEtiketi(this.yazi, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi));
}

// Yazı kutusu görünümü
InputDecoration girdiStili(String ipucu, {Color zemin = AppColors.girdiZemin, Widget? sonEk, Widget? onEk}) {
  OutlineInputBorder cizgi(Color renk) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: renk));
  return InputDecoration(
    hintText: ipucu,
    hintStyle: const TextStyle(fontSize: 15, color: AppColors.griYazi),
    filled: true,
    fillColor: zemin,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    prefixIcon: onEk,
    suffixIcon: sonEk,
    border: cizgi(AppColors.kenar),
    enabledBorder: cizgi(AppColors.kenar),
    disabledBorder: cizgi(AppColors.kenar),
    focusedBorder: cizgi(AppColors.vurguYesil),
  );
}

// Arama kutusu
class AramaKutusu extends StatelessWidget {
  final String ipucu;
  final void Function(String) degisti;
  const AramaKutusu({super.key, required this.ipucu, required this.degisti});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: degisti,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: ipucu,
        hintStyle: const TextStyle(fontSize: 15, color: AppColors.griYazi),
        prefixIcon: const Icon(Icons.search, color: AppColors.griYazi),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      ),
    );
  }
}

// Liste boşken gösterilen simge ve yazı
class BosBilgi extends StatelessWidget {
  final IconData ikon;
  final String yazi;
  const BosBilgi(this.ikon, this.yazi, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(ikon, size: 36, color: AppColors.griYazi),
          const SizedBox(height: 8),
          Text(yazi, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.griYazi)),
        ],
      ),
    );
  }
}

// Alttan açılan yüzen kart; klavye açılınca yukarı çıkar, uzunsa kayar
Future<T?> altPencere<T>(BuildContext context, String baslik, WidgetBuilder icerik) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(baslik, style: const TextStyle(fontSize: 23, color: AppColors.koyuYesil))),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Kapat',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.girdiZemin,
                      fixedSize: const Size(44, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.close, size: 20, color: AppColors.koyuYesil),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              icerik(context),
            ],
          ),
        ),
      ),
    ),
  );
}

// "Emin misin?" penceresi; onaylanırsa true döner
Future<bool> onayIste(BuildContext context, {required String baslik, required String metin, required String evet}) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(baslik, style: const TextStyle(fontSize: 20, color: AppColors.koyuYesil)),
      content: Text(metin, style: const TextStyle(fontSize: 14, color: AppColors.griYazi)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(evet)),
      ],
    ),
  );
  return sonuc ?? false;
}

void mesajGoster(BuildContext context, String yazi, {String? eylem, VoidCallback? dokun}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(yazi),
      duration: const Duration(seconds: 4),
      persist: false, // eylem butonu olsa da kendiliğinden kapansın
      action: eylem == null ? null : SnackBarAction(label: eylem, textColor: AppColors.turuncu, onPressed: dokun!),
    ));
}

// Kimyasalın yuvarlak simgesi: yanıcı = alev, diğerleri = balon
class KimyasalIkonu extends StatelessWidget {
  final String tehlike;
  final double boyut;
  const KimyasalIkonu(this.tehlike, {super.key, this.boyut = 38});

  @override
  Widget build(BuildContext context) {
    final yanici = tehlike == 'Yanıcı';
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        color: yanici ? AppColors.seftali : AppColors.naneYesili,
        shape: BoxShape.circle,
      ),
      child: Icon(yanici ? Icons.local_fire_department_outlined : Icons.science_outlined,
          size: boyut * 0.47, color: AppColors.koyuYesil),
    );
  }
}

// Dolu ve boş turuncu yıldızlar
class Yildizlar extends StatelessWidget {
  final int puan;
  final double boyut;
  const Yildizlar(this.puan, {super.key, this.boyut = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(i <= puan ? Icons.star_rounded : Icons.star_outline_rounded, size: boyut, color: AppColors.turuncu),
      ],
    );
  }
}
