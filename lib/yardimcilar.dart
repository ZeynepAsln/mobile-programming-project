const aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const gunler = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
const kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

// GEÇİCİ: giriş yapmadan gezerken (yalnızca debug modda) gösterilen örnek kişi
const ornekKullanici = {'ad': 'Elif', 'soyad': 'Yılmaz', 'rol': 'Yönetici', 'no': '10427'};

// DateTime(2026, 11, 18) -> "18 Kasım 2026" (yil: false ise "18 Kasım")
String tarihYaz(DateTime t, {bool yil = true}) {
  final gunAy = '${t.day} ${aylar[t.month - 1]}';
  return yil ? '$gunAy ${t.year}' : gunAy;
}

// Aramada büyük/küçük harf, Türkçe ı/i ve alt simge farkını kaldırır: "H₂O₂" -> "h2o2"
String aramaMetni(String yazi) {
  const altSimgeler = '₀₁₂₃₄₅₆₇₈₉';
  var sonuc = yazi.replaceAll(RegExp('[İIı]'), 'i').toLowerCase().trim();
  for (var i = 0; i < altSimgeler.length; i++) {
    sonuc = sonuc.replaceAll(altSimgeler[i], '$i');
  }
  return sonuc;
}

// QR'ın içindeki yazı -> etiket kodu; Labby etiketi değilse null: " lby-00423 " -> "LBY-00423"
String? etiketKoduCoz(String ham) {
  final kod = ham.trim().toUpperCase();
  return RegExp(r'^LBY-\d{5}$').hasMatch(kod) ? kod : null;
}

// DateTime(..., 9, 5) -> "09:05"
String saatYaz(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

bool ayniGun(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

// "Bugün", "Dün" veya "18 Kasım"
String gunYaz(DateTime t) {
  final bugun = DateTime.now();
  if (ayniGun(t, bugun)) return 'Bugün';
  if (ayniGun(t, DateTime(bugun.year, bugun.month, bugun.day - 1))) return 'Dün';
  return tarihYaz(t, yil: t.year != bugun.year);
}

// "Selin Can" -> "SC"
String basHarfler(String ad) =>
    ad.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty).take(2).map((k) => k[0]).join();
