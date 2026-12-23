import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:lab_app/yardimcilar.dart';
import 'package:lab_app/ekranlar/deney_ekle.dart';
import 'package:lab_app/ekranlar/etiket_okut.dart';
import 'package:lab_app/ekranlar/malzeme_ekle.dart';
import 'package:lab_app/modeller/deney.dart';
import 'package:lab_app/modeller/urun.dart';
import 'package:lab_app/servisler/lab_verisi.dart';

// Gerçek kamera yerine testin verdiği QR'ları "gören" kamera
class SahteKamera extends MobileScannerPlatform {
  final _goruntuler = StreamController<BarcodeCapture?>.broadcast();
  bool izinVar = true;
  int acilis = 0;

  void goster(List<String> kodlar) => _goruntuler.add(BarcodeCapture(barcodes: [
        for (final k in kodlar) Barcode(rawValue: k, format: BarcodeFormat.qrCode),
      ]));

  @override
  Stream<BarcodeCapture?> get barcodesStream => _goruntuler.stream;
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    acilis++;
    if (!izinVar) {
      throw const MobileScannerException(errorCode: MobileScannerErrorCode.permissionDenied);
    }
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.unavailable,
      size: Size(480, 480),
      numberOfCameras: 1,
    );
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> updateScanWindow(Rect? window) async {}
}

Urun urun(String id, String ad, String kod, {String konum = 'Aktif Dolap', DateTime? skt}) => Urun(
      id: id, ad: ad, formul: '', casNo: '', qrKod: kod, konsantrasyon: '', konum: konum,
      miktar: 500, baslangicMiktari: 1000, kritikSeviye: 100, birim: 'mL',
      skt: skt ?? DateTime.now().add(const Duration(days: 400)), tehlike: 'Aşındırıcı',
    );

// Ekranı ilerletir. Kameranın açılıp kapanması testin sahte saatinde bitmediği
// için arada kısa bir gerçek bekleme var.
Future<void> bekle(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.pump(const Duration(milliseconds: 300));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
  }
  await t.pump();
}

// Test bitince kamerayı kapatır; açık kalan kamera sonraki testinkini bekletir
void kameraTesti(String ad, WidgetTesterCallback govde) => testWidgets(ad, (t) async {
      try {
        await govde(t);
      } finally {
        await t.pumpWidget(const SizedBox());
        await bekle(t);
      }
    });

void main() {
  late SahteKamera kamera;

  setUp(() {
    MobileScannerPlatform.instance = kamera = SahteKamera();
    lab.kisi = {'ad': 'Elif', 'soyad': 'Yılmaz', 'rol': 'Yönetici'};
    lab.loglar = [];
    lab.aktarimIstenen.clear();
    lab.testUrunleri = [
      urun('1', 'Asetik Asit', 'LBY-00423'),
      urun('2', 'Bakır(II) Sülfat', 'LBY-00424', konum: 'Depo Dolap'),
      urun('3', 'Hidrojen Peroksit', 'LBY-00421', skt: DateTime(2020)),
    ];
  });

  Future<void> ac(WidgetTester t, Widget sayfa) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 1.5; // test yazı tipi geniş olduğu için geniş ekran
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: sayfa));
    await bekle(t);
  }

  Future<void> okut(WidgetTester t, List<String> kodlar) async {
    kamera.goster(kodlar);
    await bekle(t);
  }

  test('etiket kodu yalnızca LBY-00000 biçiminde kabul edilir', () {
    expect(etiketKoduCoz(' lby-00423\n'), 'LBY-00423');
    for (final yanlis in ['', '00423', 'LBY-423', 'LBY-004231', 'https://a.com/LBY-00423']) {
      expect(etiketKoduCoz(yanlis), isNull, reason: yanlis);
    }
  });

  kameraTesti('okutulan şişe deneye eklenir, kamera aynı kodu görmeye devam edince tekrarlanmaz', (t) async {
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00423']);
    expect(find.text('Asetik Asit'), findsOneWidget);
    expect(find.text('1 ürün'), findsOneWidget);
    await okut(t, ['LBY-00423']);
    expect(find.text('Asetik Asit zaten listede.'), findsNothing);
    expect(find.text('1 ürün'), findsOneWidget);
  });

  kameraTesti('depodaki ürün engellenir: yöneticiye Aktar, öğretmene Aktarım iste', (t) async {
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00424']);
    expect(find.text('0 ürün'), findsOneWidget);
    expect(find.text('Aktar'), findsOneWidget);
    expect(lab.loglar.single.metin, startsWith('Engellendi'));

    await t.pumpWidget(const SizedBox());
    await bekle(t);
    lab.kisi = {'ad': 'Selin', 'soyad': 'Can', 'rol': 'Öğretmen'};
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00424']);
    await t.tap(find.text('Aktarım iste'));
    expect(lab.aktarimIstenen, {'2'});
  });

  kameraTesti('tarihi geçmiş ürün engellenir ve loga yazılır', (t) async {
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00421']);
    expect(find.text('0 ürün'), findsOneWidget);
    expect(find.textContaining('son kullanma tarihi'), findsOneWidget);
    expect(lab.loglar, hasLength(1));
  });

  kameraTesti('boş etiket: yöneticiye Ürün ekle çıkar, öğretmene çıkmaz', (t) async {
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00500']);
    expect(find.text('LBY-00500 henüz bir ürüne bağlı değil.'), findsOneWidget);
    expect(find.text('Ürün ekle'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await bekle(t);
    lab.kisi = {'ad': 'Selin', 'rol': 'Öğretmen'};
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00500']);
    expect(find.textContaining('yöneticiye haber ver'), findsOneWidget);
    expect(find.text('Ürün ekle'), findsNothing);
  });

  kameraTesti('yabancı QR ve aynı anda birden fazla QR ürün eklemez', (t) async {
    await ac(t, const DeneyEkle());
    await okut(t, ['https://example.com']);
    expect(find.text('Bu QR bir Labby şişe etiketi değil.'), findsOneWidget);
    await okut(t, ['LBY-00423', 'LBY-00424']);
    expect(find.textContaining('Birden fazla QR'), findsOneWidget);
    expect(find.text('0 ürün'), findsOneWidget);
  });

  kameraTesti('envanter yüklenmeden okutulan kod boş etiket sayılmaz', (t) async {
    lab.testUrunleri = null;
    await ac(t, const DeneyEkle());
    await okut(t, ['LBY-00423']);
    expect(find.textContaining('Envanter henüz yüklenmedi'), findsOneWidget);
  });

  kameraTesti('Malzeme Ekle okutulan ürünü deneye ekler', (t) async {
    final deney = Deney(ad: 'Titrasyon', ogretmen: 'Elif Yılmaz', malzemeler: [], baslangic: DateTime.now());
    await ac(t, MalzemeEkle(deney));
    await okut(t, ['LBY-00423']);
    expect(deney.malzemeler.single.qrKod, 'LBY-00423');
    expect(find.text('1 malzeme'), findsOneWidget);
  });

  kameraTesti('QR Okut: kayıtlı şişe bilgileri açar, boş etiket kodu geri döner', (t) async {
    String? donen;
    await ac(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => donen = await Navigator.push<String>(
              context, MaterialPageRoute(builder: (_) => const EtiketOkut())),
          child: const Text('aç'),
        ),
      ),
    );
    await t.tap(find.text('aç'));
    await bekle(t);

    await okut(t, ['LBY-00423']);
    expect(find.text('Asetik Asit'), findsOneWidget);
    expect(find.text('QR no'), findsOneWidget);
    expect(donen, isNull);

    // Pencere açıkken okuma durur, kapanınca kamera yeniden açılır
    final onceki = kamera.acilis;
    await okut(t, ['LBY-00500']);
    expect(donen, isNull);
    Navigator.of(t.element(find.text('QR no'))).pop();
    await bekle(t);
    expect(kamera.acilis, onceki + 1);

    await okut(t, ['LBY-00500']);
    expect(donen, 'LBY-00500');
  });

  kameraTesti('kamera izni yoksa sebebi yazar, Tekrar dene yeniden açar', (t) async {
    kamera.izinVar = false;
    await ac(t, const DeneyEkle());
    expect(find.textContaining('Kamera izni verilmedi'), findsOneWidget);
    kamera.izinVar = true;
    await t.tap(find.text('Tekrar dene'));
    await bekle(t);
    expect(find.textContaining('Kamera izni verilmedi'), findsNothing);
  });
}
