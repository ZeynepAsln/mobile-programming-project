import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:lab_app/renkler.dart';
import 'package:lab_app/servisler/kullanici_servisi.dart';
import 'package:lab_app/ekranlar/giris.dart';
import 'package:lab_app/ekranlar/ana_sayfa.dart';
import 'package:lab_app/ekranlar/envanter.dart';
import 'package:lab_app/ekranlar/araclarim.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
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
        ),
      ),
    );
  }

  Widget _sekmeButonu(int index, IconData ikon) {
    final secili = _seciliSekme == index;
    return IconButton(
      onPressed: () => setState(() => _seciliSekme = index),
      icon: Icon(ikon, color: secili ? AppColors.turuncu : Colors.grey),
    );
  }
}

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