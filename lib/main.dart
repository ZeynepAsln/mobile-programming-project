<<<<<<< HEAD
=======

import 'package:flutter/foundation.dart';
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';
import 'package:lab_app/ekranlar/ana_sayfa.dart';
import 'package:lab_app/ekranlar/envanter.dart';
import 'package:lab_app/ekranlar/araclarim.dart';
<<<<<<< HEAD
import 'package:lab_app/ekranlar/deney_ekle.dart';
=======
import 'package:lab_app/ekranlar/deneyler.dart';
import 'package:lab_app/parcalar/alt_menu.dart';
import 'package:lab_app/servisler/lab_verisi.dart';
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9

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
      // Takvim ve saat seçiciler Türkçe açılsın
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
  static const _sayfalar = [AnaSayfa(), Envanter(), Deneyler(), Araclarim()];

<<<<<<< HEAD
  final List<Widget> _sayfalar = const [
    AnaSayfa(),
    Envanter(),
    BosSayfa(baslik: 'Deneyler'),
    Araclarim(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _sayfalar[_seciliSekme]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeneyEkle())),
        backgroundColor: AppColors.turuncu,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _sekmeButonu(0, Icons.home_outlined),
            _sekmeButonu(1, Icons.science_outlined),
            const SizedBox(width: 48),
            _sekmeButonu(2, Icons.menu_book_outlined),
            _sekmeButonu(3, Icons.grid_view_outlined),
          ],
=======
  @override
  void initState() {
    super.initState();
    lab.baslat();
    seciliSekme.value = 0;
    gecmisiGoster.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: seciliSekme,
      builder: (context, secili, _) => Scaffold(
        extendBody: true, // içerik yüzen menünün arkasından kayar
        // IndexedStack: sekme değişince sayfaların durumu (arama, filtre) kaybolmaz
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: secili, children: _sayfalar),
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
        ),
        bottomNavigationBar: AltMenu(secili: secili),
      ),
    );
  }
}
<<<<<<< HEAD

// Henüz yazılmamış sayfalar için geçici ekran
class BosSayfa extends StatelessWidget {
  final String baslik;
  const BosSayfa({super.key, required this.baslik});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(baslik, style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
=======
>>>>>>> 6153dee5caa632b50f562cc41208811606d4d0b9
