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
