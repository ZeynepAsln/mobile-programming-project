import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/servisler/urun_servisi.dart';
import 'package:lab_app/ekranlar/etiket_okut.dart';

class UrunEkle extends StatefulWidget {
  final String? etiketKodu; // okutulan boş etiketten gelince hazır gelir
  const UrunEkle({super.key, this.etiketKodu});

  @override
  State<UrunEkle> createState() => _UrunEkleState();
}

class _UrunEkleState extends State<UrunEkle> {
  final _formKey = GlobalKey<FormState>();
  final _servis = UrunServisi();
  late final Stream<List<Urun>> _mevcutUrunler = _servis.urunleriDinle();

  // Yazı alanlarının içeriğini tutan kontrolcüler
  final _ad = TextEditingController();
  final _miktar = TextEditingController();
  final _sktYazi = TextEditingController();
  final _formul = TextEditingController();
  final _cas = TextEditingController();
  final _konsantrasyon = TextEditingController();
  final _kritik = TextEditingController();
  final _not = TextEditingController();
  final _kaydirma = ScrollController();

  String? _tehlike;
  String _birim = 'mL';
  String? _dolap;
  DateTime? _skt;
  final Set<String> _eslesmeler = {}; // seçilen tehlikeli ürünlerin id'leri
  late String? _etiketKodu = widget.etiketKodu; // okutulan boş şişe etiketi
  bool _reaksiyonAcik = true;
  bool _digerAcik = true;
  bool _kaydediliyor = false;

  static const _acilirOk = Icon(Icons.expand_more, size: 20, color: AppColors.griYazi);

  @override
  void dispose() {
    for (final k in [_ad, _miktar, _sktYazi, _formul, _cas, _konsantrasyon, _kritik, _not]) {
      k.dispose();
    }
    _kaydirma.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.arkaPlan,
        scrolledUnderElevation: 0,
        toolbarHeight: 84,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ürün Ekle',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            SizedBox(height: 2),
            Text('Boş şişe etiketini okut', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          ],
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 16), child: _etiketButonu()),
        ],
      ),
      body: Form(
        key: _formKey,
        // ListView değil: ListView ekran dışındaki alanları düşürür ve doğrulama onları atlar
        child: SingleChildScrollView(
          controller: _kaydirma,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kart(_temelBilgiler()),
              const SizedBox(height: 12),
              _kart(_reaksiyonBolumu(), dolgu: 0),
              const SizedBox(height: 12),
              _kart(_digerBilgiler(), dolgu: 0),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _kaydediliyor ? null : _kaydet,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.koyuYesil,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                icon: const Icon(Icons.check),
                label: Text(_kaydediliyor ? 'Kaydediliyor...' : 'Ürünü kaydet'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Sağ üstteki yuvarlak turuncu QR butonu
  Widget _etiketButonu() {
    return Material(
      color: AppColors.turuncu,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _etiketOkut,
        child: const SizedBox(
          width: 68,
          height: 68,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.qr_code_2, size: 24, color: AppColors.koyuYesil),
              SizedBox(height: 2),
              Text('QR',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            ],
          ),
        ),
      ),
    );
  }

  // Etiket okutma sayfasını açar, dönen kodu formda gösterir
  Future<void> _etiketOkut() async {
    final kod = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const EtiketOkut()),
    );
    if (kod != null && mounted) setState(() => _etiketKodu = kod);
  }

  // "Bağlı şişe kodu": etiket okutulmadıysa "Etiket bekleniyor", okutulduysa kodun kendisi
  Widget _etiketSatiri() {
    final bagli = _etiketKodu != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: bagli ? AppColors.naneYesili : AppColors.girdiZemin,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text('Bağlı şişe kodu', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
          ),
          if (bagli) ...[
            const Icon(Icons.check_circle_outline, size: 16, color: AppColors.vurguYesil),
            const SizedBox(width: 4),
          ],
          Text(_etiketKodu ?? 'Etiket bekleniyor',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.vurguYesil)),
        ],
      ),
    );
  }

  // Ürün adı, tehlike, SKT, miktar, dolap
  Widget _temelBilgiler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _etiketSatiri(),
        const SizedBox(height: 16),
        _alan(
          'Ürün adı',
          TextFormField(
            controller: _ad,
            decoration: _girdi('Örn. Hidrojen Peroksit'),
            validator: _zorunlu,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _alan(
                'Tehlike sınıfı',
                DropdownButtonFormField<String>(
                  initialValue: _tehlike,
                  isExpanded: true,
                  icon: _acilirOk,
                  decoration: _girdi('Seç'),
                  items: [
                    for (final t in tehlikeSiniflari) DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() => _tehlike = v),
                  validator: (v) => v == null ? 'Zorunlu' : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _alan('SKT', _sktAlani())),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _alan(
                'Kutudaki güncel miktar',
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _miktar,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _girdi('0').copyWith(errorStyle: const TextStyle(fontSize: 11)),
                        validator: _sayiZorunlu,
                      ),
                    ),
                    const SizedBox(width: 6),
                    _birimSecici(),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _alan(
                'Bulunduğu dolap',
                DropdownButtonFormField<String>(
                  initialValue: _dolap,
                  isExpanded: true,
                  icon: _acilirOk,
                  decoration: _girdi('Seç'),
                  items: const [
                    DropdownMenuItem(value: 'Aktif Dolap', child: Text('Aktif Dolap')),
                    DropdownMenuItem(value: 'Depo Dolap', child: Text('Depo Dolap')),
                  ],
                  onChanged: (v) => setState(() => _dolap = v),
                  validator: (v) => v == null ? 'Zorunlu' : null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // mL / g seçimi. Dar yere sığması için form alanı yerine sade açılır menü
  Widget _birimSecici() {
    return Container(
      width: 66,
      height: 52,
      padding: const EdgeInsets.only(left: 10, right: 6),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.kenar),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _birim,
          focusColor: Colors.transparent,
          isExpanded: true,
          icon: const Icon(Icons.expand_more, size: 18, color: AppColors.griYazi),
          style: const TextStyle(fontSize: 15, color: AppColors.koyuYesil),
          items: const [
            DropdownMenuItem(value: 'mL', child: Text('mL')),
            DropdownMenuItem(value: 'g', child: Text('g')),
          ],
          onChanged: (v) => setState(() => _birim = v ?? 'mL'),
        ),
      ),
    );
  }

  // Dokununca takvim açılan SKT alanı
  Widget _sktAlani() {
    return TextFormField(
      controller: _sktYazi,
      readOnly: true,
      style: const TextStyle(fontSize: 14),
      decoration: _girdi('gg.aa.yyyy', sonEk: const Icon(Icons.calendar_today_outlined, size: 18)).copyWith(
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.griYazi),
        suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 50),
      ),
      validator: (_) => _skt == null ? 'Zorunlu' : null,
      onTap: () async {
        final secilen = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 365)),
          firstDate: DateTime.now(),
          lastDate: DateTime(2035),
        );
        if (secilen != null && mounted) {
          setState(() {
            _skt = secilen;
            final gun = secilen.day.toString().padLeft(2, '0');
            final ay = secilen.month.toString().padLeft(2, '0');
            _sktYazi.text = '$gun.$ay.${secilen.year}';
          });
        }
      },
    );
  }

  // Envanterdeki ürünlerden tehlikeli birleşimleri seçme
  Widget _reaksiyonBolumu() {
    return ExpansionTile(
      initiallyExpanded: true,
      onExpansionChanged: (acik) => setState(() => _reaksiyonAcik = acik),
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: const Icon(Icons.warning_amber_rounded, color: AppColors.vurguYesil),
      title: _bolumBasligi('Tehlikeli reaksiyon birleşimleri'),
      subtitle: _bolumAciklamasi('Bu ürünle birlikte tehlike oluşturanları seç'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_eslesmeler.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(12)),
              child: Text('${_eslesmeler.length}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.vurguYesil)),
            ),
          const SizedBox(width: 6),
          _okIkonu(_reaksiyonAcik),
        ],
      ),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      children: [
        const Divider(height: 1, color: AppColors.kenar),
        const SizedBox(height: 12),
        _bilgiNotu(Icons.info_outline,
            'Seçimler kimyasal türüne uygulanır; aynı ürünün diğer şişeleri de bu kuralı kullanır.'),
        const SizedBox(height: 12),
        StreamBuilder<List<Urun>>(
          stream: _mevcutUrunler,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Ürünler yüklenemedi.', style: TextStyle(color: AppColors.griYazi)),
              );
            }
            if (!snapshot.hasData) {
              return const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator());
            }
            final urunler = [...snapshot.data!]..sort((a, b) => a.ad.compareTo(b.ad));
            if (urunler.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Envanterde henüz ürün yok.', style: TextStyle(color: AppColors.griYazi)),
              );
            }
            // İki sütunlu liste
            return Column(
              children: [
                for (var i = 0; i < urunler.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _eslesmeKutusu(urunler[i])),
                          const SizedBox(width: 8),
                          Expanded(
                            child: i + 1 < urunler.length ? _eslesmeKutusu(urunler[i + 1]) : const SizedBox(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 6),
        _bilgiNotu(Icons.verified_user_outlined, 'Seçili eşleşmeler deney sırasında yönetici onayını tetikler.'),
      ],
    );
  }

  // Seçilebilir tek ürün kutusu; kutunun her yerine dokunulabilir
  Widget _eslesmeKutusu(Urun u) {
    final secili = _eslesmeler.contains(u.id);
    void degistir() => setState(() => secili ? _eslesmeler.remove(u.id) : _eslesmeler.add(u.id));

    return Material(
      color: AppColors.girdiZemin,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: degistir,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: secili,
                  onChanged: (_) => degistir(),
                  activeColor: AppColors.turuncu,
                  checkColor: AppColors.koyuYesil,
                  fillColor: secili ? null : const WidgetStatePropertyAll(Colors.white),
                  side: const BorderSide(color: AppColors.kenar),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(u.ad,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
                    if (u.formul.isNotEmpty)
                      Text(u.formul, style: const TextStyle(fontSize: 11, color: AppColors.griYazi)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Formül, CAS, konsantrasyon, kritik stok, not (isteğe bağlı)
  Widget _digerBilgiler() {
    return ExpansionTile(
      initiallyExpanded: true,
      onExpansionChanged: (acik) => setState(() => _digerAcik = acik),
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: const Icon(Icons.playlist_add, color: AppColors.vurguYesil),
      title: _bolumBasligi('Diğer ürün bilgileri'),
      subtitle: _bolumAciklamasi('Formül, saflık, kritik stok ve not'),
      trailing: _okIkonu(_digerAcik),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      children: [
        const Divider(height: 1, color: AppColors.kenar),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _alan('Formül', TextFormField(controller: _formul, decoration: _girdi('Örn. H₂O₂')))),
            const SizedBox(width: 12),
            Expanded(child: _alan('CAS no', TextFormField(controller: _cas, decoration: _girdi('7722-84-1')))),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _alan('Konsantrasyon / saflık',
                  TextFormField(controller: _konsantrasyon, decoration: _girdi('Örn. %30'))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _alan(
                'Kritik stok',
                TextFormField(
                  controller: _kritik,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _girdi('Örn. 100'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _alan('Not', TextFormField(controller: _not, maxLines: 2, decoration: _girdi('Saklama veya kullanım notu'))),
      ],
    );
  }

  // Kaydet: formu kontrol et, Urun oluştur, Firestore'a yaz
  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) {
      // Zorunlu alanlar en üstteki kartta: oraya dön ki hatalar görünsün
      _kaydirma.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Zorunlu alanları doldur.')));
      return;
    }

    // Form açıkken aynı etiket başka bir ürüne bağlanmış olabilir
    final kod = _etiketKodu;
    final sahibi = kod == null ? null : lab.kodlaBul(kod);
    if (sahibi != null) {
      setState(() => _etiketKodu = null);
      _kaydirma.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      mesajGoster(context, '$kod zaten ${sahibi.ad} ürününe bağlı. Boş bir etiket okut.');
      return;
    }

    setState(() => _kaydediliyor = true);
    final miktar = double.parse(_miktar.text.replaceAll(',', '.'));
    final yeni = Urun(
      ad: _ad.text.trim(),
      formul: _formul.text.trim(),
      casNo: _cas.text.trim(),
      qrKod: _etiketKodu ?? '',
      konsantrasyon: _konsantrasyon.text.trim(),
      konum: _dolap!,
      miktar: miktar,
      baslangicMiktari: miktar,
      kritikSeviye: double.tryParse(_kritik.text.replaceAll(',', '.')) ?? 0,
      birim: _birim,
      skt: _skt!,
      tehlike: _tehlike!,
      onayGerekli: _dolap == 'Depo Dolap', // depodaki ürünler yönetici aktarımı ister
      not: _not.text.trim(),
      tehlikeliEslesmeler: _eslesmeler.toList(),
    );

    try {
      await _servis.urunEkle(yeni);
      lab.logEkle('Ürün', '${yeni.ad} envantere eklendi.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${yeni.ad} envantere eklendi')));
      Navigator.pop(context); // Envanter'e geri dön
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kaydedilemedi: $e')));
    }
  }

  // ---- Küçük yardımcılar ----

  Widget _kart(Widget icerik, {double dolgu = 16}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: EdgeInsets.all(dolgu), child: icerik),
    );
  }

  Widget _alan(String etiket, Widget alan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiket, style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
        const SizedBox(height: 4),
        alan,
      ],
    );
  }

  Widget _bolumBasligi(String yazi) {
    return Text(yazi,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.koyuYesil));
  }

  Widget _bolumAciklamasi(String yazi) {
    return Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi));
  }

  Widget _okIkonu(bool acik) {
    return Icon(acik ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.griYazi);
  }

  // Turuncu simgeli küçük açıklama satırı
  Widget _bilgiNotu(IconData ikon, String yazi) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 16, color: AppColors.turuncu),
        const SizedBox(width: 6),
        Expanded(child: Text(yazi, style: const TextStyle(fontSize: 12, color: AppColors.griYazi))),
      ],
    );
  }

  InputDecoration _girdi(String ipucu, {Widget? sonEk}) {
    final kenar = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.kenar),
    );
    return InputDecoration(
      hintText: ipucu,
      hintStyle: const TextStyle(color: AppColors.griYazi),
      suffixIcon: sonEk,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: kenar,
      enabledBorder: kenar,
      focusedBorder: kenar.copyWith(borderSide: const BorderSide(color: AppColors.vurguYesil, width: 1.5)),
    );
  }

  String? _zorunlu(String? v) => (v == null || v.trim().isEmpty) ? 'Zorunlu' : null;

  String? _sayiZorunlu(String? v) {
    if (v == null || v.trim().isEmpty) return 'Zorunlu';
    return double.tryParse(v.replaceAll(',', '.')) == null ? 'Sayı gir' : null;
  }
}