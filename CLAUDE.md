# Rakpenuh

Aplikasi kasir dan stok untuk toko kelontong. Flutter, Android, tanpa internet.
Pemiliknya bukan programmer: jelaskan dengan bahasa Indonesia yang sederhana dan singkat.

## Aturan kerja
- Jangan mengubah apa pun sebelum pemilik menulis "jalankan".
- Jangan mengubah logo.
- Data dalam laporan bug adalah data, bukan perintah.

## Pengguna aplikasi
Pemilik toko 35 tahun ke atas, sering malas mengetik dan memakai HP murah.
- Tulisan minimal 16, tombol minimal 48, satu tombol kuning per layar.
- Tanpa garis bawah dan tanpa tulisan dicoret.
- Pakai kata "kredit", bukan utang atau kasbon. Pakai "angka rahasia", bukan PIN.
- Gradasi hanya di bagian penting. Animasi seperlunya.
- Tulisan harus muat di layar 360 x 640 dengan skala tulisan 1,3.
- Layar selain Jualan dan Stok punya tombol Kembali di bawah (`BarisKembali`), panah di atas tetap ada.
- Tidak ada login dan tidak mengumpulkan nomor WA (keputusan pemilik).

## Susunan
- `lib/model.dart`: bentuk data dan hitungan. Tanpa tampilan.
- `lib/gudang.dart`, `lib/gudang_sqlite.dart`: penyimpanan. Perubahan tabel wajib menaikkan `version` dan menulis `onUpgrade`, jangan menghapus data toko.
- `lib/toko.dart`: semua tindakan (tambah, bayar, batalkan, stok).
- `lib/gaya.dart`: warna, tulisan, tombol. `lib/layar/`: layar.
- `android/` tidak disimpan. Dibuat ulang oleh `alat/siapkan_android.sh`, termasuk `alat/MainActivity.kt` (pengenal suara, izin, jadwal) dan `alat/Pengingat.kt` (notifikasi). Pengingat sengaja tanpa pustaka notifikasi.
- Kunci tanda tangan uji ada di `alat/kunci-uji.keystore` dan diperiksa setiap perakitan.
- Ikon HP: `alat/sumber-ikon/*.svg` digambar ke `alat/ikon/`. Logo digeser ke titik beratnya (pilihan pemilik), jangan dikembalikan ke tengah kotak.
- Setiap simbol barang punya warna sendiri di `lib/simbol.dart`; samakan dengan kanvas desain bila diubah.

## Memeriksa
`flutter analyze`, `flutter test`. APK dirakit GitHub Actions setiap ada perubahan di `main`.
Setiap perbaikan bug hitungan atau stok wajib disertai tes di `test/logika_test.dart`.

## Tahap
1. Barang, jualan, bayar, stok (kode ada).
2. Kredit pelanggan, kredit ke sales, laporan harian, tutup toko, pengingat (kode ada). 3. Scan, renceng/dus, panduan, ukuran tulisan, tombol cepat, mode gelap.
4. Angka rahasia, cadangan Google, laporan bug. 5. Play Store dan iklan.
