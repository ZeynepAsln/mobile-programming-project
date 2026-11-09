const aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

// DateTime(2026, 11, 18) -> "18 Kasım 2026" (yil: false ise "18 Kasım")
String tarihYaz(DateTime t, {bool yil = true}) {
  final gunAy = '${t.day} ${aylar[t.month - 1]}';
  return yil ? '$gunAy ${t.year}' : gunAy;
}