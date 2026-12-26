# KasirKita

Aplikasi kasir (Point of Sale) berbasis **Flutter** untuk Praktikum 6 Pemrograman Mobile dengan fitur pemindaian QR Code produk dan katalog QR produk.

## Fitur
- **Katalog Produk (Sumber QR)**: Menampilkan daftar produk toko (`BRG-001` s/d `BRG-004`) lengkap dengan QR Code, nama, dan harga dalam format Rupiah.
- **Mesin Kasir (POS)**:
  - Memindai QR Code produk menggunakan kamera (`mobile_scanner`) lengkap dengan bingkai bidik dan tombol senter.
  - Otomatis menambah `quantity` dan menghitung ulang subtotal jika produk yang sama dipindai berulang.
  - Menampilkan dialog **Produk Tidak Dikenal** jika kode QR tidak ada di database.
  - Geser (*swipe*) item ke kiri untuk menghapus produk dari keranjang, dilengkapi pesan `SnackBar`.
  - Tombol kosongkan keranjang dan dialog konfirmasi pembayaran (**Bayar Sekarang**).

## Package yang Digunakan
- [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) — pemindai QR Code via kamera
- [`qr_flutter`](https://pub.dev/packages/qr_flutter) — pembuat tampilan QR Code di halaman katalog
- [`intl`](https://pub.dev/packages/intl) — format mata uang Rupiah (`id_ID`)

## Struktur `lib/`
```text
lib/
  main.dart
  models/
    cart_item.dart
    product_model.dart
  pages/
    catalog_page.dart
    pos_page.dart
    scanner_page.dart
```

## Cara Menjalankan
1. Clone repository ini lalu masuk ke folder proyek:
   ```bash
   git clone https://github.com/andangpurwwa/P6-PemMob_2300016104_AndangPurwanto.git
   cd P6-PemMob_2300016104_AndangPurwanto
   ```
2. Pasang dependensi:
   ```bash
   flutter pub get
   ```
3. Sambungkan HP Android (dengan **USB debugging** aktif) atau jalankan Android Emulator, lalu jalankan aplikasi:
   ```bash
   flutter run
   ```

> **Catatan izin kamera:** Izin `android.permission.CAMERA` sudah ditambahkan di `android/app/src/main/AndroidManifest.xml`. Untuk iOS, tambahkan `NSCameraUsageDescription` pada `ios/Runner/Info.plist` jika dijalankan di perangkat iOS.
