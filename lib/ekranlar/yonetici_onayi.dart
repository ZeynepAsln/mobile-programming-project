import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/deney_bilgileri.dart';

// Tehlikeli madde içeren deney için 60 saniyelik karar ekranı.
// Süre dolarsa talep ikincil yetkili öğretmene geçer; ilk verilen karar geçerlidir.
class YoneticiOnayi extends StatefulWidget {
  final Deney deney;
  const YoneticiOnayi(this.deney, {super.key});

  @override
  State<YoneticiOnayi> createState() => _YoneticiOnayiState();
}

class _YoneticiOnayiState extends State<YoneticiOnayi> {
  late final Timer _sayac;

  Deney get _deney => widget.deney;

  @override
  void initState() {
    super.initState();
    _sayac = Timer.periodic(const Duration(milliseconds: 250), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _sayac.cancel();
    super.dispose();
  }

  void _karar(bool onaylandi) {
    final mesajlar = ScaffoldMessenger.of(context);
    final gezgin = Navigator.of(context);
    lab.kararVer(_deney, onaylandi);
    sekmeyeGit(context, 0);
    mesajlar
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(onaylandi ? '${_deney.ad} onaylandı ve başladı.' : '${_deney.ad} reddedildi, deney iptal edildi.'),
        persist: false,
        action: onaylandi
            ? SnackBarAction(
                label: 'Deneyi aç',
                textColor: AppColors.turuncu,
                onPressed: () => gezgin.push(MaterialPageRoute(builder: (_) => DeneyBilgileri(_deney))),
              )
            : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final kalan = _deney.kalanSure;
    final saniye = (kalan.inMilliseconds / 1000).ceil();
    final sureDoldu = saniye == 0;
    final kararVerebilir = lab.kararVerebilir(_deney);

    return Scaffold(
      backgroundColor: AppColors.seftali,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _baslik(sureDoldu),
            const SizedBox(height: 20),
            _deneyKarti(),
            const SizedBox(height: 20),
            const Text('Karar için kalan süre',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppColors.onayYazi)),
            const SizedBox(height: 14),
            Center(child: _geriSayim(kalan, saniye, sureDoldu)),
            const SizedBox(height: 20),
            Text(
              kararVerebilir
                  ? 'Deneyi ve malzemeleri inceleyerek karar ver.'
                  : (sureDoldu
                      ? 'Talep, okuldaki ikincil yetkili öğretmene iletildi.'
                      : 'Yöneticinin kararı bekleniyor. Bu sayfadan ayrılabilirsin.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.onayGri),
            ),
            const SizedBox(height: 12),
            if (kararVerebilir) ...[
              _buton('Onayla', Icons.check_circle_outline, true, () => _karar(true)),
              const SizedBox(height: 10),
              _buton('Reddet', Icons.close, false, () => _karar(false)),
            ] else
              _buton('Talebi geri çek', Icons.undo, false, () {
                lab.talebiGeriCek(_deney);
                Navigator.pop(context);
              }),
          ],
        ),
      ),
    );
  }

  Widget _baslik(bool sureDoldu) {
    Widget kutu(Widget ic) => Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(16)),
          child: ic,
        );
    return Row(
      children: [
        kutu(const Icon(Icons.verified_user_outlined, size: 20, color: AppColors.onayButonu)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Yönetici Onayı', style: TextStyle(fontSize: 28, height: 1.2, color: AppColors.onayYazi)),
              Text(sureDoldu ? 'İkincil yetkiliye aktarıldı' : 'Deney için karar bekleniyor',
                  style: const TextStyle(fontSize: 13, color: AppColors.onayGri)),
            ],
          ),
        ),
        // Figma'da yok: karar vermeden çıkabilmek için
        kutu(IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Sonra karar ver',
          icon: const Icon(Icons.close, size: 20, color: AppColors.onayYazi),
        )),
      ],
    );
  }

  Widget _deneyKarti() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFFFFCF9), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DENEY', style: TextStyle(fontSize: 11, color: AppColors.onayGri)),
          const SizedBox(height: 4),
          Text(_deney.ad, style: const TextStyle(fontSize: 20, color: AppColors.onayYazi)),
          const SizedBox(height: 10),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.bant,
                child: Text(basHarfler(_deney.ogretmen),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onayYazi)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Öğretmen', style: TextStyle(fontSize: 12, color: AppColors.onayGri)),
                    Text(_deney.ogretmen,
                        style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.onayYazi)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.bant),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.uyari),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Tehlikeli malzemeler', style: TextStyle(fontSize: 13, color: AppColors.onayYazi)),
              ),
              Rozet('${_deney.tehlikeliler.length} malzeme', renk: AppColors.uyari, zemin: AppColors.koyuSeftali),
            ],
          ),
          const SizedBox(height: 10),
          for (final m in _deney.malzemeler)
            if (_deney.tehlikeliler.contains(m.ad))
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: AppColors.seftali, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(
                        m.tehlike == 'Yanıcı' ? Icons.local_fire_department_outlined : Icons.science_outlined,
                        size: 16,
                        color: AppColors.uyari),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(m.ad, style: const TextStyle(fontSize: 13, color: AppColors.onayYazi)),
                    ),
                    Text(m.tehlike, style: const TextStyle(fontSize: 12, color: AppColors.onayGri)),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _geriSayim(Duration kalan, int saniye, bool sureDoldu) {
    final oran = kalan.inMilliseconds / LabVerisi.onaySuresi.inMilliseconds;
    return CustomPaint(
      painter: _SureHalkasi(oran),
      child: SizedBox(
        width: 210,
        height: 210,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${'${saniye ~/ 60}'.padLeft(2, '0')}:${'${saniye % 60}'.padLeft(2, '0')}',
                style: const TextStyle(fontSize: 32, color: AppColors.onayYazi)),
            const SizedBox(height: 6),
            Text(sureDoldu ? 'Aktarıldı' : 'Karar bekleniyor',
                style: const TextStyle(fontSize: 12, color: AppColors.onayYazi)),
          ],
        ),
      ),
    );
  }

  Widget _buton(String yazi, IconData ikon, bool dolu, VoidCallback dokun) {
    return FilledButton.icon(
      onPressed: dokun,
      style: FilledButton.styleFrom(
        backgroundColor: dolu ? AppColors.onayButonu : const Color(0xFFFFF8F5),
        foregroundColor: dolu ? Colors.white : AppColors.uyari,
        side: dolu ? null : const BorderSide(color: AppColors.uyari),
        minimumSize: const Size.fromHeight(58), // eldivenle de basılabilsin
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      icon: Icon(ikon, size: 20),
      label: Text(yazi, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    );
  }
}

// Kalan süreye göre kısalan turuncu halka
class _SureHalkasi extends CustomPainter {
  final double oran; // 1 = tam, 0 = süre doldu
  _SureHalkasi(this.oran);

  @override
  void paint(Canvas canvas, Size size) {
    final orta = size.center(Offset.zero);
    final r = size.width / 2;
    final cizgi = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFEFC3B2);
    canvas.drawCircle(orta, r, cizgi);
    canvas.drawCircle(orta, r - 24, Paint()..color = const Color(0xFFFFFCF9));
    canvas.drawCircle(orta, r - 14, cizgi..strokeWidth = 6);
    canvas.drawArc(
      Rect.fromCircle(center: orta, radius: r - 14),
      -pi / 2, // saat 12 yönünden başla
      2 * pi * oran,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD9683F),
    );
  }

  @override
  bool shouldRepaint(_SureHalkasi eski) => eski.oran != oran;
}
