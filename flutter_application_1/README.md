# KopiKita Coffee

Aplikasi coffee shop responsif berbasis Flutter dan Dart. Seluruh produk dan pesanan menggunakan data dummy lokal, sehingga aplikasi dapat dicoba tanpa backend. Foto produk dimuat dari Unsplash dan membutuhkan koneksi internet; aplikasi menampilkan ikon kopi jika gambar tidak tersedia.

## Fitur

- Landing page dengan navigasi Beranda, Menu, About, Contact, hero, dan promo carousel.
- Daftar produk dengan pencarian, filter kategori, rating, harga, dan favorit.
- Halaman detail produk dengan ukuran dan jumlah pesanan.
- Keranjang dengan tambah/kurangi/hapus jumlah serta total otomatis.
- Checkout dengan validasi data pelanggan, ringkasan, dan pilihan pembayaran.
- Dashboard penjual untuk melihat pesanan checkout dan memverifikasi pesanan.
- Halaman daftar dan login dengan validasi, toggle visibilitas kata sandi, serta akun demo lokal (tanpa backend).
- Form kontak dengan validasi dan konfirmasi demo.
- Layout menyesuaikan ukuran layar ponsel, tablet, dan desktop.

## Struktur

```text
lib/
  data/coffee_products.dart
  main.dart
  models/coffee_product.dart
  screens/
    cart_screen.dart
    checkout_screen.dart
    demo_auth.dart
    home_screen.dart
    login_screen.dart
    product_detail_screen.dart
    register_screen.dart
  theme/app_theme.dart
  widgets/
    coffee_image.dart
    product_card.dart
test/widget_test.dart
```

## Menjalankan dari VS Code

1. Pasang Flutter SDK dan ekstensi **Flutter** (Dart ikut terpasang) di VS Code.
2. Buka folder proyek ini di VS Code dan pilih emulator/perangkat melalui **Flutter: Select Device**.
3. Buka terminal di folder proyek, lalu jalankan:

   ```sh
   flutter pub get
   flutter run
   ```

   Atau tekan **F5** untuk menjalankan konfigurasi Flutter dari VS Code.

## Memeriksa aplikasi

```sh
flutter analyze
flutter test
```

### Akun demo

- Email: `demo@kopikita.com`
- Kata sandi: `KopiKita123`

Akun baru yang dibuat melalui halaman daftar dapat digunakan untuk login selama aplikasi masih berjalan. Data akun demo tidak disimpan ke backend atau dipertahankan setelah aplikasi dimulai ulang.

Dependency UI tambahan hanya `material_ui` (dipakai oleh Flutter SDK proyek ini); `cupertino_icons` tetap dari template awal.
