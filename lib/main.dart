
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/ekranlar/ana_sayfa.dart';
import 'package:lab_app/ekranlar/envanter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';
import 'package:lab_app/ekranlar/araclarim.dart';
import 'package:lab_app/ekranlar/hazirlaniyor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // Web yalnızca önizleme için: web ayarı olmadığından Android ayarı kullanılıyor
    options: kIsWeb
        ? DefaultFirebaseOptions.android
        : DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LabApp());
}


class LabApp extends StatelessWidget {
  const LabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laboratuvar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.koyuYesil,
          primary: AppColors.koyuYesil,
          secondary: AppColors.turuncu,
        ),
        scaffoldBackgroundColor: AppColors.arkaPlan,
      ),
      // Giriş yapılmışsa uygulama, yapılmamışsa giriş ekranı
      home: StreamBuilder<User?>(
        stream: KullaniciServisi().oturumDurumu(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.data == null ? const GirisEkrani() : const AnaIskelet();
        },
      ),
    );
  }
}

class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  int _seciliSekme = 0;

  late final List<Widget> _sayfalar = [
    AnaSayfa(sekmeyeGit: _sekmeyeGit),
    const Envanter(),
    const HazirlaniyorIcerik(ikon: Icons.menu_book_outlined), // Deneyler
    const Araclarim(),
  ];

  void _sekmeyeGit(int index) {
    FocusManager.instance.primaryFocus?.unfocus(); // arama kutusu açıksa klavyeyi kapat
    setState(() => _seciliSekme = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // içerik yüzen menünün arkasından kayar
      // IndexedStack: sekme değişince sayfaların durumu (arama, yapılacaklar) kaybolmaz
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _seciliSekme, children: _sayfalar),
      ),
      bottomNavigationBar: _altMenu(),
    );
  }

  // Figma'daki yüzen kapsül menü, ortasında turuncu Deney Ekle butonu
  Widget _altMenu() {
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
                    _sekmeButonu(0, Icons.home_outlined, 'Ana Sayfa'),
                    _sekmeButonu(1, Icons.hive_outlined, 'Envanter'),
                    const SizedBox(width: 56),
                    _sekmeButonu(2, Icons.menu_book_outlined, 'Deneyler'),
                    _sekmeButonu(3, Icons.grid_view_outlined, 'Araçlarım'),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: FloatingActionButton(
                  tooltip: 'Deney ekle',
                  elevation: 2,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Hazirlaniyor(baslik: 'Deney Ekle', ikon: Icons.science_outlined),
                    ),
                  ),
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

  Widget _sekmeButonu(int index, IconData ikon, String ad) {
    final secili = _seciliSekme == index;
    return IconButton(
      onPressed: () => _sekmeyeGit(index),
      tooltip: ad,
      isSelected: secili,
      style: IconButton.styleFrom(
        fixedSize: const Size(48, 48),
        backgroundColor: secili ? AppColors.seftali : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(ikon, color: secili ? AppColors.koyuTuruncu : AppColors.koyuYesil),
    );
  }
}
