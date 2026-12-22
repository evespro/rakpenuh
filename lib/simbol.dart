// Gambar garis untuk tombol dan barang. Diambil dari desain Rakpenuh.
// Jangan diubah satu per satu; ubah di desain lebih dulu.

/// Ikon tombol, kotak 24 x 24.
const Map<String, String> ikonGaris = {
  'cart': 'M3 4h2l2.4 11h10.2L20 7H6M9 20h.01M17 20h.01',
  'box': 'M4 8l8-4 8 4v9l-8 4-8-4zM4 8l8 4 8-4M12 12v9',
  'cari': 'M10.5 4a6.500 6.500 0 100 13 6.500 6.500 0 000-13zM15.500 15.500L20 20',
  'plus': 'M12 5v14M5 12h14',
  'minus': 'M5 12h14',
  'back': 'M15 5l-7 7 7 7',
  'next': 'M9 5l7 7-7 7',
  'check': 'M5 12l5 5 9-10',
  'x': 'M6 6l12 12M18 6L6 18',
  'undo': 'M9 14L4 9l5-5M4 9h10a6 6 0 010 12h-3',
  'trash': 'M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13',
  'edit': 'M4 20h4L19 9l-4-4L4 16z',
  'keys': 'M6 6h.01M12 6h.01M18 6h.01M6 12h.01M12 12h.01M18 12h.01M6 18h.01M12 18h.01M18 18h.01',
  'cash': 'M3 7h18v10H3zM12 14.5a2.5 2.5 0 100-5 2.5 2.5 0 000 5zM6 10v4M18 10v4',
  'masuk': 'M12 4v12M6 11l6 6 6-6M4 21h16',
  'cam': 'M4 8h4l2-3h4l2 3h4v11H4zM12 17a4 4 0 100-8 4 4 0 000 8z',
  'mic': 'M12 3a3 3 0 013 3v5a3 3 0 01-6 0V6a3 3 0 013-3zM6 11a6 6 0 0012 0M12 17v4M9 21h6',
  'copy': 'M9 9h11v11H9zM5 15H4V4h11v1',
  'book': 'M5 4h14v16H5zM9 4v16M12 9h4M12 13h4',
  'chart': 'M4 20h16M7 20v-7M12 20V5M17 20v-10',
  'truck': 'M3 6h11v10H3zM14 10h4l3 3v3h-7M7 19a2 2 0 100-4 2 2 0 000 4zM17 19a2 2 0 100-4 2 2 0 000 4z',
  'nota': 'M6 3h12v18l-3-2-3 2-3-2-3 2zM9 8h6M9 12h6',
  'door': 'M4 20h16M6 20V4h12v16M14 12h.01',
  'bell': 'M6 16V11a6 6 0 0112 0v5l2 2H4zM10 21h4',
  'cal': 'M5 6h14v14H5zM5 10h14M9 3v5M15 3v5',
  'pause': 'M8 5v14M16 5v14',
  'warn': 'M12 4l9 16H3zM12 10v4M12 17h.01',
  'clock': 'M12 3a9 9 0 100 18 9 9 0 000-18zM12 7v5l3 2',
  'del': 'M9 6h11v12H9l-5-6zM12 10l4 4M16 10l-4 4',
  'store': 'M4 10l2-5h12l2 5M5 10v10h14V10M4 10h16M10 20v-5h4v5',
  'people': 'M9 11a3.5 3.5 0 100-7 3.5 3.5 0 000 7zM3 20a6 6 0 0112 0M16 5a3 3 0 010 6M18 14a5 5 0 013 5',
};

/// Simbol barang, kotak 64 x 64: warna latar, warna garis, isi SVG.
/// Setiap simbol punya warna sendiri supaya mudah dibedakan sekilas.
class SimbolBarang {
  const SimbolBarang(this.latar, this.garis, this.isi);
  final int latar;
  final String garis;
  final String isi;
}

const Map<String, SimbolBarang> simbolBarang = {
  'Minyak': SimbolBarang(
    0xFFFCF6C5,
    '#71670f',
    '<path d="M25 7h12v7H25zM25 14c0 5-10 8-10 17v22a4 4 0 004 4h26a4 4 0 004-4V31c0-9-12-12-12-17"></path><path d="M32 30c4 5 6 8 6 11a6 6 0 01-12 0c0-3 2-6 6-11z"></path>',
  ),
  'Sabun mandi': SimbolBarang(
    0xFFF7C9E2,
    '#6e214a',
    '<rect x="8" y="30" width="48" height="24" rx="10"></rect><rect x="19" y="37" width="26" height="10" rx="5"></rect><circle cx="43" cy="17" r="6"></circle><circle cx="28" cy="13" r="3.500"></circle>',
  ),
  'Beras': SimbolBarang(
    0xFFEEE7D3,
    '#615738',
    '<path d="M20 16h24l7 36a5 5 0 01-5 6H18a5 5 0 01-5-6zM18 8h28l-3 8H21z"></path><path d="M27 34v5M37 34v5M32 43v5"></path>',
  ),
  'Mi instan': SimbolBarang(
    0xFFFCDFC5,
    '#7b4414',
    '<path d="M14 8h36v48H14zM14 15h36M14 49h36"></path><path d="M21 27c4-4 7 4 11 0s7 4 11 0M21 37c4-4 7 4 11 0s7 4 11 0"></path>',
  ),
  'Kopi': SimbolBarang(
    0xFFF2D7CF,
    '#62392c',
    '<path d="M12 25h32v17a12 12 0 01-12 12h-8a12 12 0 01-12-12zM44 30h4a7 7 0 010 14h-4M22 10v8M34 10v8"></path>',
  ),
  'Teh': SimbolBarang(
    0xFFDDF4CD,
    '#3b5c23',
    '<path d="M14 26h36v30H14zM14 26l6-9h24l6 9M32 17V8h9"></path><path d="M25 48c-2-10 5-14 14-14 1 9-4 15-14 14zM25 48l7-7"></path>',
  ),
  'Air minum': SimbolBarang(
    0xFFC5EEFC,
    '#175f78',
    '<path d="M26 7h12v7H26zM26 14c0 6-7 8-7 15v24a4 4 0 004 4h18a4 4 0 004-4V29c0-7-7-9-7-15M19 32h26M19 45h26"></path>',
  ),
  'Telur': SimbolBarang(
    0xFFFCE8C5,
    '#7e5611',
    '<path d="M32 8c10 0 17 16 17 29a17 19 0 01-34 0C15 24 22 8 32 8z"></path><path d="M23 36c0-7 3-13 6-16"></path>',
  ),
  'Snack': SimbolBarang(
    0xFFFCD0C5,
    '#7e2711',
    '<path d="M14 9h36v46H14zM14 16h36M14 48h36"></path><circle cx="32" cy="32" r="8"></circle>',
  ),
  'Wafer': SimbolBarang(
    0xFFD2CBF6,
    '#2e2367',
    '<path d="M8 18h48v28H8zM8 27h48M8 37h48M20 18v9M32 18v9M44 18v9M20 37v9M32 37v9M44 37v9"></path>',
  ),
  'Roti': SimbolBarang(
    0xFFF6E9CB,
    '#675223',
    '<path d="M14 32c-9-6-4-20 18-20s27 14 18 20v20a3 3 0 01-3 3H17a3 3 0 01-3-3z"></path><path d="M24 28v12M34 28v12"></path>',
  ),
  'Gula': SimbolBarang(
    0xFFD3EAEE,
    '#385c61',
    '<path d="M14 8h36v48H14zM14 16h36"></path><path d="M20 38h12v12H20zM32 38h12v12H32zM26 26h12v12H26z"></path>',
  ),
  'Susu': SimbolBarang(
    0xFFC9D7F7,
    '#21386e',
    '<path d="M17 24l7-10h16l7 10v32H17zM24 14V8h16v6M17 24h30M17 40h30"></path>',
  ),
  'Deterjen': SimbolBarang(
    0xFFC6FAF3,
    '#1a7468',
    '<path d="M14 8h36v48H14zM14 16h36"></path><path d="M26 26l-6 5 3 5 3-2v13h12V34l3 2 3-5-6-5c-2 4-10 4-12 0z"></path>',
  ),
  'Sampo': SimbolBarang(
    0xFFE4CBF6,
    '#4d246b',
    '<path d="M27 7h10v8H27zM22 15h20v7H22zM19 22h26v35H19z"></path><path d="M32 32c3 4 5 6 5 9a5 5 0 01-10 0c0-3 2-5 5-9z"></path>',
  ),
  'Rokok': SimbolBarang(
    0xFFE7DFD9,
    '#524c47',
    '<path d="M15 26h34v31H15zM15 36h34M22 26V12h6v14M34 26V7h6v19"></path>',
  ),
  'Permen': SimbolBarang(
    0xFFF9C8ED,
    '#711e5c',
    '<circle cx="32" cy="32" r="12"></circle><path d="M22 25L8 18v28l14-7M42 25l14-7v28l-14-7M27 36c2-6 8-6 10 0"></path>',
  ),
  'Gas': SimbolBarang(
    0xFFCBF6D9,
    '#246b3c',
    '<path d="M25 8h14v8H25zM28 16v6M36 16v6M20 22h24a7 7 0 017 7v18a7 7 0 01-7 7H20a7 7 0 01-7-7V29a7 7 0 017-7zM21 54v4h22v-4"></path><path d="M32 30c4 4 5 6 5 9a5 5 0 01-10 0c0-3 1-5 5-9z"></path>',
  ),
  'Obat': SimbolBarang(
    0xFFFCC5C5,
    '#781717',
    '<path d="M10 18h44v36H10zM24 18v-7h16v7"></path><path d="M32 27v18M23 36h18"></path>',
  ),
  'Tepung': SimbolBarang(
    0xFFE4E6E7,
    '#484c51',
    '<path d="M14 8h36v48H14zM14 16h36M32 50V26M32 33l-7-5M32 33l7-5M32 42l-7-5M32 42l7-5"></path>',
  ),
  'Bumbu': SimbolBarang(
    0xFFEDF6CB,
    '#535f20',
    '<path d="M14 8h36v48H14zM14 15h36"></path><path d="M25 27c12-2 17 8 14 20-11 0-16-8-14-20zM25 27l-4-4"></path>',
  ),
  'Kecap': SimbolBarang(
    0xFFF3CED5,
    '#642a36',
    '<path d="M27 6h10v9H27zM27 15c0 9-9 9-9 18v24h28V33c0-9-9-9-9-18M18 36h28M18 50h28"></path>',
  ),
  'Popok': SimbolBarang(
    0xFFCEF3E3,
    '#2a644c',
    '<path d="M8 16h48v10c-8 2-14 9-14 17v7H22v-7c0-8-6-15-14-17zM8 23h48"></path>',
  ),
  'Lainnya': SimbolBarang(
    0xFFD5D8EC,
    '#3d415c',
    '<path d="M8 21l24-12 24 12v24L32 57 8 45zM8 21l24 12 24-12M32 33v24"></path>',
  ),
};
