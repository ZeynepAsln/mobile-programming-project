import 'package:flutter/material.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';

// Alt menüde açık olan sekme (0: Ana Sayfa, 1: Envanter, 2: Deneyler, 3: Araçlarım)
final seciliSekme = ValueNotifier<int>(0);

// Deneyler sekmesi hangi listeyle açılsın (true = Geçmiş deneylerim)
final gecmisiGoster = ValueNotifier<bool>(false);

// AnaIskelet başka bir sayfanın üstüne açılırsa bu adla açılır
const anaRota = '/ana';

// Üstteki sayfaları kapatıp istenen sekmeyi açar
void sekmeyeGit(BuildContext context, int index) {
  FocusManager.instance.primaryFocus?.unfocus(); // klavye açıksa kapat
  seciliSekme.value = index;
  Navigator.of(context).popUntil((r) => r.isFirst || r.settings.name == anaRota);
}

void sayfaAc(BuildContext context, Widget sayfa) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => sayfa));
}

// Figma'daki yüzen kapsül menü, ortasında turuncu Deney Ekle butonu
class AltMenu extends StatelessWidget {
  final int? secili; // null = hiçbir sekme vurgulanmaz
  final bool deneyEkleAcik; // Deney Ekle sayfasındayken + yeniden açmasın
  const AltMenu({super.key, this.secili, this.deneyEkleAcik = false});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SizedBox(
          height: 72,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.kenar),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1416332D), blurRadius: 16, offset: Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _sekmeButonu(context, 0, Icons.home_outlined, 'Ana Sayfa'),
                    _sekmeButonu(context, 1, Icons.hive_outlined, 'Envanter'),
                    const SizedBox(width: 56),
                    _sekmeButonu(context, 2, Icons.menu_book_outlined, 'Deneyler'),
                    _sekmeButonu(context, 3, Icons.grid_view_outlined, 'Araçlarım'),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: FloatingActionButton(
                  heroTag: null, // aynı buton birkaç sayfada olduğu için geçiş animasyonu kapalı
                  tooltip: 'Deney ekle',
                  elevation: 2,
                  onPressed: () {
                    if (!deneyEkleAcik) sayfaAc(context, const DeneyEkle());
                  },
                  backgroundColor: AppColors.turuncu,
                  foregroundColor: AppColors.koyuYesil,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.add),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sekmeButonu(BuildContext context, int index, IconData ikon, String ad) {
    final acik = secili == index;
    return IconButton(
      onPressed: () => sekmeyeGit(context, index),
      tooltip: ad,
      isSelected: acik,
      style: IconButton.styleFrom(
        fixedSize: const Size(48, 48),
        backgroundColor: acik ? AppColors.seftali : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(ikon, color: acik ? AppColors.koyuTuruncu : AppColors.koyuYesil),
    );
  }
}
