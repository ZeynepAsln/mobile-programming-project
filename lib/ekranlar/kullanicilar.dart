import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/modeller/kayitlar.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/parcalar/ortak.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
import 'package:lab_app/ekranlar/kullanici_ekle.dart';

// Yöneticinin hesapları ve yetkileri yönettiği liste.
// Örnek veriyle çalışır; hesaplar henüz Firebase'e yazılmaz.
class Kullanicilar extends StatefulWidget {
  const Kullanicilar({super.key});

  @override
  State<Kullanicilar> createState() => _KullanicilarState();
}

class _KullanicilarState extends State<Kullanicilar> {
  String? _acikNo; // düzenleme kartı açık olan kullanıcı

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AltMenu(secili: 3),
      body: ListenableBuilder(
        listenable: lab,
        builder: (context, _) => ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16 + MediaQuery.paddingOf(context).top, 16, 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            SayfaBasligi(
              baslik: 'Kullanıcılar',
              altBaslik: 'Hesapları ve yetkileri yönet',
              sag: IconButton(
                onPressed: () => sayfaAc(context, const KullaniciEkle()),
                tooltip: 'Kullanıcı ekle',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.turuncu,
                  fixedSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.add, color: AppColors.koyuYesil),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text('Kullanıcı listesi',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                ),
                Rozet('${lab.kullanicilar.length} kullanıcı'),
              ],
            ),
            const SizedBox(height: 12),
            for (final k in lab.kullanicilar) _kullaniciKarti(k),
          ],
        ),
      ),
    );
  }

  Widget _kullaniciKarti(Kullanici k) {
    final acik = _acikNo == k.no;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Kart(
        ic: EdgeInsets.zero,
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _acikNo = acik ? null : k.no),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: k.rol == 'Yönetici' ? AppColors.seftali : AppColors.naneYesili,
                      child: Text(basHarfler(k.tamAd),
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.tamAd,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
                          Text(k.ikincilYetki ? '${k.rol} · İkincil yetkili' : k.rol,
                              style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Rozet(k.no),
                    const SizedBox(width: 8),
                    Icon(acik ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.griYazi),
                  ],
                ),
              ),
            ),
            if (acik) ...[
              const Divider(height: 1, color: AppColors.kenar),
              _Duzenle(k, key: ValueKey(k.no)),
            ],
          ],
        ),
      ),
    );
  }
}

// Açılan kartın içi: ad, soyad ve ikincil yetki değişebilir; rol ve numara sabittir
class _Duzenle extends StatefulWidget {
  final Kullanici kullanici;
  const _Duzenle(this.kullanici, {super.key});

  @override
  State<_Duzenle> createState() => _DuzenleState();
}

class _DuzenleState extends State<_Duzenle> {
  Kullanici get k => widget.kullanici;

  late final _ad = TextEditingController(text: k.ad);
  late final _soyad = TextEditingController(text: k.soyad);
  late bool _ikincil = k.ikincilYetki;

  @override
  void dispose() {
    _ad.dispose();
    _soyad.dispose();
    super.dispose();
  }

  bool get _degisti {
    final ad = _ad.text.trim();
    final soyad = _soyad.text.trim();
    return ad.isNotEmpty &&
        soyad.isNotEmpty &&
        (ad != k.ad || soyad != k.soyad || _ikincil != k.ikincilYetki);
  }

  void _guncelle() {
    FocusManager.instance.primaryFocus?.unfocus();
    k.ad = _ad.text.trim();
    k.soyad = _soyad.text.trim();
    k.ikincilYetki = _ikincil;
    lab.logEkle('Kullanıcı', '${k.tamAd} (${k.no}) güncellendi.');
    mesajGoster(context, '${k.tamAd} güncellendi.');
  }

  Future<void> _sifreyiYenile() async {
    final evet = await onayIste(
      context,
      baslik: 'Şifre yenilensin mi?',
      metin: '${k.tamAd} için yeni bir geçici kod üretilir. Sonraki girişte kendi şifresini yeniden belirler.',
      evet: 'Yenile',
    );
    if (!evet || !mounted) return;
    final kod = lab.geciciKodUret();
    lab.logEkle('Kullanıcı', '${k.tamAd} (${k.no}) için şifre yenilendi.');
    await geciciKoduGoster(context, k, kod);
  }

  @override
  Widget build(BuildContext context) {
    final yonetici = k.rol == 'Yönetici';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _alan('İsim', _ad)),
              const SizedBox(width: 10),
              Expanded(child: _alan('Soyisim', _soyad)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AcilirSecici<String>(
                      etiket: 'Rol',
                      deger: k.rol,
                      secenekler: {k.rol: k.rol},
                      kapali: true,
                      sec: (_) {},
                    ),
                    const SizedBox(height: 4),
                    const Text('Rol oluşturulduktan sonra değişmez.',
                        style: TextStyle(fontSize: 11, color: AppColors.griYazi)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AlanEtiketi('Kullanıcı no'),
                    const SizedBox(height: 4),
                    Container(
                      height: 48,
                      width: double.infinity,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.girdiZemin,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.kenar),
                      ),
                      child: Text(k.no, style: const TextStyle(color: AppColors.griYazi)),
                    ),
                    const SizedBox(height: 4),
                    const Text('Giriş ve log kayıtları için sabittir.',
                        style: TextStyle(fontSize: 11, color: AppColors.griYazi)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          IkincilYetkiKutusu(
            deger: _ikincil,
            degisti: yonetici ? null : (v) => setState(() => _ikincil = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _sifreyiYenile,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.girdiZemin,
                    foregroundColor: AppColors.koyuYesil,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const FittedBox(
                    child: Row(
                      children: [
                        Icon(Icons.key_outlined, size: 18),
                        SizedBox(width: 6),
                        Text('Şifreyi yenile', style: TextStyle(fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: AnaButon('Güncelle', ikon: Icons.check, dokun: _degisti ? _guncelle : null)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _alan(String etiket, TextEditingController kontrol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlanEtiketi(etiket),
        const SizedBox(height: 4),
        TextField(
          controller: kontrol,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: girdiStili(etiket, zemin: Colors.white),
        ),
      ],
    );
  }
}

// "İkincil yönetici yetkisi" kutusu; degisti null ise kapalı (yönetici zaten yetkili)
class IkincilYetkiKutusu extends StatelessWidget {
  final bool deger;
  final void Function(bool)? degisti;
  const IkincilYetkiKutusu({super.key, required this.deger, required this.degisti});

  @override
  Widget build(BuildContext context) {
    final acik = degisti != null;
    return Material(
      color: acik ? AppColors.naneYesili : AppColors.girdiZemin,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: acik ? () => degisti!(!deger) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            children: [
              Checkbox(
                value: deger,
                onChanged: acik ? (v) => degisti!(v!) : null,
                activeColor: AppColors.vurguYesil,
                side: const BorderSide(color: AppColors.griYazi),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('İkincil yönetici yetkisi',
                        style: TextStyle(fontSize: 13, color: acik ? AppColors.koyuYesil : AppColors.griYazi)),
                    Text(
                        acik
                            ? 'Onay başka bir yetkiliye aktarılırsa işlem yapabilir.'
                            : 'Yönetici hesabı zaten tam yetkilidir.',
                        style: const TextStyle(fontSize: 12, color: AppColors.griYazi)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Numara ve tek kullanımlık geçici kod; kod bir daha gösterilmez
Future<void> geciciKoduGoster(BuildContext context, Kullanici k, String kod) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Geçici kod hazır', style: TextStyle(fontSize: 20, color: AppColors.koyuYesil)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${k.tamAd} bu bilgilerle "İlk kurulum" ekranından kendi şifresini belirler.',
              style: const TextStyle(fontSize: 13, color: AppColors.griYazi)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.naneYesili, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                Text('Kullanıcı no: ${k.no}', style: const TextStyle(color: AppColors.koyuYesil)),
                const SizedBox(height: 4),
                SelectableText(kod,
                    style: const TextStyle(
                        fontSize: 28, letterSpacing: 4, fontWeight: FontWeight.w500, color: AppColors.koyuYesil)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text('Kod bir kez kullanılır ve bu pencere kapanınca tekrar gösterilmez.',
              style: TextStyle(fontSize: 12, color: AppColors.griYazi)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: '${k.no} / $kod')),
          child: const Text('Kopyala'),
        ),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Tamam')),
      ],
    ),
  );
}
