import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LabApp());
}

// Figma'daki renkler (yaklaşık, sonra tam kodlarla güncelleriz)
class AppColors {
  static const koyuYesil = Color(0xFF1E3A32);
  static const turuncu = Color(0xFFE9794B);
  static const arkaPlan = Color(0xFFF4F3EF);
  static const naneYesili = Color(0xFFDDEFE6);
  static const seftali = Color(0xFFFCE8DD);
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
      home: const AnaIskelet(),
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
    BosSayfa(baslik: 'Ana Sayfa'),
    BosSayfa(baslik: 'Envanter'),
    BosSayfa(baslik: 'Deneyler'),
    BosSayfa(baslik: 'Araçlarım'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _sayfalar[_seciliSekme]),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Deney Ekle ekranı buraya gelecek
        },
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