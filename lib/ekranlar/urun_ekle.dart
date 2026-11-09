import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/urun_servisi.dart';

class UrunEkle extends StatefulWidget {
  const UrunEkle({super.key});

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

  String? _tehlike;
  String _birim = 'mL';
  String? _dolap;
  DateTime? _skt;
  final Set<String> _eslesmeler = {}; // seçilen tehlikeli ürünlerin id'leri
  bool _kaydediliyor = false;

  static const _tehlikeSiniflari = [
    'Oksitleyici', 'Aşındırıcı', 'Yanıcı', 'Toksik', 'Çevreye zararlı', 'Tehlikesiz',
  ];

  @override
  void dispose() {
    for (final k in [_ad, _miktar, _sktYazi, _formul, _cas, _konsantrasyon, _kritik, _not]) {
      k.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.arkaPlan,
        title: const Text('Ürün Ekle'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: AppColors.turuncu),
              tooltip: 'QR/NFC',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('QR/NFC okuma, Deney Ekle adımında eklenecek.')),
              ),
              icon: const Icon(Icons.qr_code_scanner),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Boş şişe etiketini okut', style: TextStyle(color: AppColors.griYazi)),
            const SizedBox(height: 12),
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
              ),
              icon: const Icon(Icons.check),
              label: Text(_kaydediliyor ? 'Kaydediliyor...' : 'Ürünü kaydet'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Ürün adı, tehlike, SKT, miktar, dolap
  Widget _temelBilgiler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.arkaPlan, borderRadius: BorderRadius.circular(12)),
          child: const Row(
            children: [
              Expanded(
                child: Text('Bağlı şişe kodu', style: TextStyle(fontSize: 13, color: AppColors.griYazi)),
              ),
              Text('Etiket bekleniyor',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
            ],
          ),
        ),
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
                  decoration: _girdi('Seç'),
                  items: [
                    for (final t in _tehlikeSiniflari) DropdownMenuItem(value: t, child: Text(t)),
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
                        decoration: _girdi('0'),
                        validator: _sayiZorunlu,
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 72,
                      child: DropdownButtonFormField<String>(
                        initialValue: _birim,
                        isExpanded: true,
                        decoration: _girdi(''),
                        items: const [
                          DropdownMenuItem(value: 'mL', child: Text('mL')),
                          DropdownMenuItem(value: 'g', child: Text('g')),
                        ],
                        onChanged: (v) => setState(() => _birim = v ?? 'mL'),
                      ),
                    ),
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

  // Dokununca takvim açılan SKT alanı
  Widget _sktAlani() {
    return TextFormField(
      controller: _sktYazi,
      readOnly: true,
      decoration: _girdi('gg.aa.yyyy', sonEk: const Icon(Icons.calendar_today_outlined, size: 18)),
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
      shape: const Border(),
      collapsedShape: const Border(),
      leading: const Icon(Icons.warning_amber_rounded, color: AppColors.koyuYesil),
      title: Text(
        'Tehlikeli reaksiyon birleşimleri (${_eslesmeler.length})',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.koyuYesil),
      ),
      subtitle: const Text('Bu ürünle birlikte tehlike oluşturanları seç', style: TextStyle(fontSize: 12)),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: [
        StreamBuilder<List<Urun>>(
          stream: _mevcutUrunler,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator());
            }
            final urunler = snapshot.data!..sort((a, b) => a.ad.compareTo(b.ad));
            return Column(
              children: [
                for (final u in urunler)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.turuncu,
                    value: _eslesmeler.contains(u.id),
                    onChanged: (secili) => setState(() {
                      if (secili == true) {
                        _eslesmeler.add(u.id);
                      } else {
                        _eslesmeler.remove(u.id);
                      }
                    }),
                    title: Text(u.ad),
                    subtitle: Text(u.formul),
                  ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.verified_user_outlined, size: 16, color: AppColors.griYazi),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text('Seçili eşleşmeler deney sırasında yönetici onayını tetikler.',
                          style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // Formül, CAS, konsantrasyon, kritik stok, not (isteğe bağlı)
  Widget _digerBilgiler() {
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      leading: const Icon(Icons.notes, color: AppColors.koyuYesil),
      title: const Text('Diğer ürün bilgileri',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.koyuYesil)),
      subtitle: const Text('Formül, CAS, saflık, kritik stok ve not', style: TextStyle(fontSize: 12)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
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
    if (!_formKey.currentState!.validate()) return;

    setState(() => _kaydediliyor = true);
    final miktar = double.parse(_miktar.text.replaceAll(',', '.'));
    final yeni = Urun(
      ad: _ad.text.trim(),
      formul: _formul.text.trim(),
      casNo: _cas.text.trim(),
      qrKod: '',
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

  InputDecoration _girdi(String ipucu, {Widget? sonEk}) {
    final kenar = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );
    return InputDecoration(
      hintText: ipucu,
      suffixIcon: sonEk,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: kenar,
      enabledBorder: kenar,
    );
  }

  String? _zorunlu(String? v) => (v == null || v.trim().isEmpty) ? 'Zorunlu' : null;

  String? _sayiZorunlu(String? v) {
    if (v == null || v.trim().isEmpty) return 'Zorunlu';
    return double.tryParse(v.replaceAll(',', '.')) == null ? 'Sayı gir' : null;
  }
}