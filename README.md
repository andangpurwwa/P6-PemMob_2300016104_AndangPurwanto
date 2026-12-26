# KasirKita - Praktikum 6 (QR Code)

Folder ini berisi isi `lib/` yang siap pakai. Cara paling aman (semua OS):

## Langkah 1 - Buat proyek Flutter kosong
```
flutter create kasir_kita
cd kasir_kita
flutter pub add mobile_scanner qr_flutter intl
```

## Langkah 2 - Timpa folder lib
Hapus isi `kasir_kita/lib/` bawaan, lalu salin SELURUH isi folder `lib/` dari folder ini
(main.dart, models/, pages/) ke `kasir_kita/lib/`.

Hasil akhir:
```
lib/
  main.dart
  models/  product_model.dart, cart_item.dart
  pages/   catalog_page.dart, pos_page.dart, scanner_page.dart
```

## Langkah 3 - Izin kamera Android
Buka `android/app/src/main/AndroidManifest.xml`, tambahkan DI ATAS tag `<application`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
```
Kalau build error soal minSdk: buka `android/app/build.gradle(.kts)`, set `minSdk = 23`
(atau sesuai README package mobile_scanner).

iOS (kalau perlu): tambahkan `NSCameraUsageDescription` di `ios/Runner/Info.plist`.

## Langkah 4 - Jalankan di HP asli
Aktifkan USB debugging, sambungkan HP, lalu:
```
flutter pub get
flutter run
```

## Cara pakai
1. Menu "Lihat Katalog (Sumber QR)" -> tampilkan QR produk (di laptop/HP lain).
2. Menu "Masuk ke Mesin Kasir" -> scan QR.
3. Atur qty, geser untuk hapus, tekan "Bayar Sekarang".
