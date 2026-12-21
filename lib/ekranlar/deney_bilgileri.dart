import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/malzeme_ekle.dart';

// Aktif deneyin miktar, sonuç, sınıf, süre ve notları.
// Her değişiklik deney nesnesine hemen yazılır; sayfadan çıkınca kaybolmaz.
class DeneyBilgileri extends StatefulWidget {
  final Deney deney;
  final bool sonaGit; // "Deneyi bitir" ile açıldıysa sayfanın sonuna kaydır
  const DeneyBilgileri(this.deney, {super.key, this.sonaGit = false});

  @override
  State<DeneyBilgileri> createState() => _DeneyBilgileriState();
}

class _DeneyBilgileriState extends State<DeneyBilgileri> {
  final _kaydirma = ScrollController();
  final _adOdak = FocusNode();
  late final _ad = TextEditingController(text: _deney.ad);
  late final _sure = TextEditingController(text: '${_deney.sureDk ?? _deney.gecenDakika}');
  late final _not = TextEditingController(text: _deney.not);

  Deney get _deney => widget.deney;

  @override
  void initState() {
    super.initState();
    _adOdak.addListener(() {
      if (!_adOdak.hasFocus && _ad.text.trim().isEmpty) _ad.text = _deney.ad;
    });
    if (widget.sonaGit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _kaydirma.animateTo(_kaydirma.position.maxScrollExtent,
            duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      });
    }
  }

  @override
  void dispose() {
    _kaydirma.dispose();
    _adOdak.dispose();
    _ad.dispose();
    _sure.dispose();
    _not.dispose();
    super.dispose();
  }

  Future<void> _malzemeEkle() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => MalzemeEkle(_deney)));
    if (mounted) setState(() {});
  }

  Future<void> _bitir() async {
    final engel = lab.bitirmeEngeli(_deney);
    if (engel != null) {
      mesajGoster(context, engel);
      return;
    }
    final kullanilan = _deney.malzemeler.where((m) => m.miktar > 0);
    final girilmeyen = _deney.malzemeler.where((m) => m.miktar == 0);
    final evet = await onayIste(
      context,
      baslik: 'Deney bitirilsin mi?',
      metin: [
        if (kullanilan.isNotEmpty)
          'Stoktan düşülecek:\n${kullanilan.map((m) => '• ${m.ad}: ${m.miktarYazisi}').join('\n')}',
        if (girilmeyen.isNotEmpty)
          'Miktar girilmedi, kullanılmadı sayılacak:\n${girilmeyen.map((m) => '• ${m.ad}').join('\n')}',
      ].join('\n\n'),
      evet: 'Bitir',
    );
    if (!evet || !mounted) return;
    lab.deneyiBitir(_deney);
    mesajGoster(context, '${_deney.ad} geçmiş deneylerine eklendi.');
    gecmisiGoster.value = true;
    sekmeyeGit(context, 2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _kaydirma,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SayfaBasligi(
                  baslik: 'Deney Bilgileri', altBaslik: 'Kameraya dönerek malzeme ekleyebilirsin.', geri: true),
              const SizedBox(height: 16),
              _puanKarti(),
              const SizedBox(height: 12),
              _malzemelerKarti(),
              const SizedBox(height: 12),
              _sonucKarti(),
              const SizedBox(height: 12),
              _sinifVeSure(),
              const SizedBox(height: 12),
              Kart(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AlanEtiketi('Deney notu'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _not,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (v) => _deney.not = v,
                      decoration: girdiStili('Gözlemlerini ve sonraki deneme için notlarını buraya yaz...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AnaButon('Deneyi bitir', ikon: Icons.check_circle_outline, dokun: _bitir),
              const SizedBox(height: 12),
              const Text('Tamamlanan deney, geçmiş deneylerine eklenir.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _puanKarti() {
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Deneyini puanla', style: TextStyle(fontSize: 13, color: AppColors.koyuYesil)),
              ),
              _deney.tehlikeliler.isEmpty
                  ? const Rozet('Onay gerekmedi', ikon: Icons.check_circle_outline)
                  : const Rozet('Onaylandı', ikon: Icons.check_circle_outline),
            ],
          ),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _deney.puan = _deney.puan == i ? 0 : i),
                  tooltip: '$i yıldız',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 44),
                  style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  icon: Icon(i <= _deney.puan ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 32, color: AppColors.turuncu),
                ),
              const Spacer(),
              Text('${_deney.puan} / 5', style: const TextStyle(color: AppColors.vurguYesil)),
            ],
          ),
          const AlanEtiketi('Deney adı'),
          const SizedBox(height: 4),
          TextField(
            controller: _ad,
            focusNode: _adOdak,
            maxLength: 60,
            onChanged: (v) {
              if (v.trim().isEmpty) return; // boş bırakılırsa eski ad korunur
              _deney.ad = v.trim();
              lab.degisti();
            },
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil),
            decoration: girdiStili(
              'Deney adı',
              sonEk: IconButton(
                onPressed: _adOdak.requestFocus,
                tooltip: 'Adı düzenle',
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.vurguYesil),
              ),
            ).copyWith(counterText: ''),
          ),
        ],
      ),
    );
  }

  Widget _malzemelerKarti() {
    return Kart(
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Malzemeler',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              ),
              Text('${_deney.malzemeler.length} malzeme',
                  style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              SizedBox(width: 10),
              Expanded(child: AlanEtiketi('Malzeme')),
              AlanEtiketi('Kullanılan miktar'),
              SizedBox(width: 50),
            ],
          ),
          const SizedBox(height: 6),
          for (final m in _deney.malzemeler)
            _MiktarSatiri(m, key: ObjectKey(m), degisti: () => setState(() {})),
          const SizedBox(height: 2),
          TextButton.icon(
            onPressed: _malzemeEkle,
            style: TextButton.styleFrom(foregroundColor: AppColors.vurguYesil),
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: const Text('Malzeme ekle'),
          ),
        ],
      ),
    );
  }

  Widget _sonucKarti() {
    Widget secenek(String yazi, IconData ikon, bool deger, Color renk, Color zemin) {
      final secili = _deney.basarili == deger;
      return Expanded(
        child: OutlinedButton.icon(
          onPressed: () => setState(() => _deney.basarili = deger),
          style: OutlinedButton.styleFrom(
            backgroundColor: secili ? zemin : AppColors.girdiZemin,
            foregroundColor: secili ? renk : AppColors.griYazi,
            side: BorderSide(color: secili ? renk : AppColors.girdiZemin),
            minimumSize: const Size.fromHeight(44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(ikon, size: 18),
          label: Text(yazi),
        ),
      );
    }

    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AlanEtiketi('Deney sonucu'),
          const SizedBox(height: 6),
          Row(
            children: [
              secenek('Başarılı', Icons.check_circle_outline, true, AppColors.vurguYesil, AppColors.naneYesili),
              const SizedBox(width: 8),
              secenek('Başarısız', Icons.close, false, AppColors.uyari, AppColors.seftali),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sinifVeSure() {
    return Kart(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AcilirSecici<String>(
              etiket: 'Sınıf',
              deger: _deney.sinif,
              secenekler: {for (final s in siniflar) s: s},
              sec: (v) => setState(() => _deney.sinif = v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AlanEtiketi('Deney süresi'),
                const SizedBox(height: 4),
                SizedBox(
                  height: 48,
                  child: TextField(
                    controller: _sure,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    onChanged: (v) => _deney.sureDk = int.tryParse(v) ?? 0,
                    decoration: girdiStili('0', onEk: const Icon(Icons.schedule, size: 18, color: AppColors.griYazi))
                        .copyWith(suffixText: 'dk'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Malzeme adı, − / + butonları, klavyeyle miktar girişi ve birim
class _MiktarSatiri extends StatefulWidget {
  final DeneyMalzemesi malzeme;
  final VoidCallback degisti;
  const _MiktarSatiri(this.malzeme, {super.key, required this.degisti});

  @override
  State<_MiktarSatiri> createState() => _MiktarSatiriState();
}

class _MiktarSatiriState extends State<_MiktarSatiri> {
  late final _kontrol = TextEditingController(text: sayiYaz(m.miktar));
  final _odak = FocusNode();

  DeneyMalzemesi get m => widget.malzeme;

  @override
  void initState() {
    super.initState();
    _odak.addListener(() {
      // Kutuya girince eski sayı seçilir, çıkınca boş bırakıldıysa 0 yazılır
      if (_odak.hasFocus) {
        _kontrol.selection = TextSelection(baseOffset: 0, extentOffset: _kontrol.text.length);
      } else {
        _kontrol.text = sayiYaz(m.miktar);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _kontrol.dispose();
    _odak.dispose();
    super.dispose();
  }

  void _artir(double fark) {
    m.miktar = (m.miktar + fark).clamp(0, 99999).toDouble();
    _kontrol.text = sayiYaz(m.miktar);
    widget.degisti();
  }

  @override
  Widget build(BuildContext context) {
    final u = lab.malzemeninUrunu(m);
    final fazla = u != null && m.temelMiktar > u.miktar; // stoktan fazla yazıldı
    final kenar = fazla ? AppColors.uyari : (_odak.hasFocus ? AppColors.vurguYesil : AppColors.kenar);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(color: AppColors.girdiZemin, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.ad,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                Text(
                  fazla
                      ? 'Stokta ${u.miktarYaz(u.miktar)}'
                      : [m.qrKod, m.konsantrasyon].where((y) => y.isNotEmpty).join(' · '),
                  style: TextStyle(fontSize: 11, color: fazla ? AppColors.uyari : AppColors.griYazi),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: kenar, width: fazla || _odak.hasFocus ? 1.5 : 1),
            ),
            child: Row(
              children: [
                _adimButonu(Icons.remove, 'Azalt', m.miktar == 0 ? null : () => _artir(-1)),
                SizedBox(
                  width: 38,
                  child: TextField(
                    controller: _kontrol,
                    focusNode: _odak,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d{0,5}([.,]\d{0,2})?')),
                    ],
                    onChanged: (v) {
                      m.miktar = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                      widget.degisti();
                    },
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil),
                    decoration: const InputDecoration(
                        border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                  ),
                ),
                _adimButonu(Icons.add, 'Artır', () => _artir(1)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            height: 36,
            width: 62,
            padding: const EdgeInsets.only(left: 10, right: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.kenar),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: m.birim,
                isExpanded: true,
                focusColor: Colors.transparent,
                icon: const Icon(Icons.expand_more, size: 16, color: AppColors.griYazi),
                style: const TextStyle(fontSize: 13, color: AppColors.koyuYesil),
                items: [for (final b in m.birimler) DropdownMenuItem(value: b, child: Text(b))],
                onChanged: (v) {
                  m.birim = v!;
                  widget.degisti();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _adimButonu(IconData ikon, String aciklama, VoidCallback? dokun) {
    return IconButton(
      onPressed: dokun,
      tooltip: aciklama,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 36),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: Icon(ikon, size: 15, color: dokun == null ? AppColors.kenar : AppColors.vurguYesil),
    );
  }
}
