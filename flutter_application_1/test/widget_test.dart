import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/coffee_product.dart';

void main() {
  test('formatRupiah formats Indonesian thousands separators', () {
    expect(formatRupiah(18000), 'Rp18.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });

  testWidgets('landing page displays the shop and searchable menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());

    expect(find.text('KopiKita'), findsOneWidget);
    expect(
      find.text('Nikmati Setiap Tegukan, Temukan Kebahagiaan.'),
      findsOneWidget,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(find.text('Temukan kopi favoritmu'), findsOneWidget);
    expect(find.text('Espresso'), findsWidgets);
  });

  testWidgets('mobile bottom navigation scrolls to the menu', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Temukan kopi favoritmu')).dy,
      lessThan(844),
    );
  });

  testWidgets('customer can add a coffee, adjust quantity, and check out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah ke keranjang').first);
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keranjang belanja'));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang (1)'), findsOneWidget);
    expect(find.text('Rp18.000'), findsWidgets);
    await tester.tap(find.byTooltip('Tambah jumlah'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang (2)'), findsOneWidget);
    expect(find.text('Rp36.000'), findsWidgets);

    await tester.tap(find.text('Lanjut ke Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Informasi Pelanggan'), findsOneWidget);
    final checkoutScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.textContaining('Buat Pesanan'),
      400,
      scrollable: checkoutScroll,
    );
    await tester.tap(find.textContaining('Buat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama pelanggan wajib diisi'), findsOneWidget);

    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 1800),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Pelanggan Demo');
    await tester.enterText(fields.at(1), '081234567890');
    await tester.enterText(fields.at(2), 'Jl. Kopi No. 1, Bandung');
    await tester.scrollUntilVisible(
      find.text('QRIS').first,
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const ValueKey('payment-qr-code')), findsNothing);
    await tester.tap(find.text('Bayar di Tempat'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('payment-qr-code')), findsNothing);
    await tester.tap(find.text('QRIS').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('payment-qr-code')), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('Buat Pesanan'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.textContaining('Buat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan berhasil dibuat!'), findsOneWidget);
    expect(find.textContaining('QRIS'), findsWidgets);
    expect(find.byKey(const ValueKey('payment-qr-code')), findsOneWidget);
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keranjang belanja'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjangmu masih kosong'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Akun'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('role-seller')));
    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'penjual@kopikita.com');
    await tester.enterText(loginFields.at(1), 'KopiKita123');
    await tester.tap(
      find.descendant(of: find.byType(Form).last, matching: find.text('Masuk')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Lihat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Masuk'), findsOneWidget);
    expect(find.text('Pelanggan Demo'), findsOneWidget);
    expect(find.text('QRIS'), findsOneWidget);
    await tester.ensureVisible(find.text('Verifikasi Pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verifikasi Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Terverifikasi'), findsOneWidget);
    expect(find.text('Verifikasi Pesanan'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Riwayat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    expect(find.text('Pelanggan Demo'), findsOneWidget);
    expect(find.text('081234567890'), findsOneWidget);
    expect(find.text('Terverifikasi'), findsOneWidget);
    expect(find.textContaining('Pembayaran · QRIS'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Status pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Pesanan Saya'), findsOneWidget);
    expect(
      find.text(
        'Pesananmu sudah diverifikasi oleh penjual dan sedang diproses.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Estimasi pengantaran: sekitar'),
      findsOneWidget,
    );
  });

  testWidgets('header opens login page and validates demo credentials', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
    final loginButton = find.descendant(
      of: find.byType(Form).last,
      matching: find.text('Masuk'),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo@kopikita.com');
    await tester.enterText(fields.at(1), 'KopiKita123');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Login demo berhasil!'), findsOneWidget);
  });

  testWidgets('seller login opens the seller dashboard', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('role-seller')));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'penjual@kopikita.com');
    await tester.enterText(fields.at(1), 'KopiKita123');
    await tester.tap(
      find.descendant(of: find.byType(Form).last, matching: find.text('Masuk')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Penjual'), findsOneWidget);
    expect(find.text('Halo, Demo Penjual'), findsOneWidget);
    expect(find.text('Katalog Toko'), findsOneWidget);
    expect(
      find.text('Nikmati Setiap Tegukan, Temukan Kebahagiaan.'),
      findsNothing,
    );

    tester.view.physicalSize = const Size(390, 600);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Kelola Produk'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Katalog Toko')).dy, lessThan(600));

    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Dashboard'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Halo, Demo Penjual')).dy,
      lessThan(200),
    );

    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Pesanan Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Masuk'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Keluar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nikmati Setiap Tegukan, Temukan Kebahagiaan.'),
      findsOneWidget,
    );
  });

  testWidgets('seller can add, update, and delete a catalog product', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('role-seller')));

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'penjual@kopikita.com');
    await tester.enterText(loginFields.at(1), 'KopiKita123');
    await tester.tap(
      find.descendant(of: find.byType(Form).last, matching: find.text('Masuk')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu penjual'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Masuk'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Tambah Produk'));
    await tester.pumpAndSettle();

    var productFields = find.byType(TextFormField);
    await tester.enterText(productFields.at(0), 'Cold Brew Test');
    await tester.enterText(productFields.at(1), 'Cold Brew');
    await tester.enterText(productFields.at(2), 'Kopi seduh dingin');
    await tester.enterText(productFields.at(3), '31000');
    await tester.tap(find.text('Tambah').last);
    await tester.pumpAndSettle();
    expect(find.text('Cold Brew Test'), findsOneWidget);
    expect(find.text('Rp31.000'), findsOneWidget);

    await tester.ensureVisible(find.text('Cold Brew Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aksi produk Cold Brew Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit produk'));
    await tester.pumpAndSettle();
    productFields = find.byType(TextFormField);
    await tester.enterText(productFields.at(0), 'Cold Brew Updated');
    await tester.enterText(productFields.at(3), '32000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Cold Brew Updated'), findsOneWidget);
    expect(find.text('Rp32.000'), findsOneWidget);

    await tester.ensureVisible(find.text('Cold Brew Updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aksi produk Cold Brew Updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('Cold Brew Updated'), findsNothing);
  });

  testWidgets('customer can register and then sign in with the new account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KopiKitaApp());
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Gabung bersama KopiKita'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Pelanggan Baru');
    await tester.enterText(fields.at(1), 'pelanggan@example.com');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia123');
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pendaftaran berhasil. Silakan masuk dengan akun baru.'),
      findsOneWidget,
    );
    await tester.enterText(fields.first, 'pelanggan@example.com');
    await tester.enterText(fields.at(1), 'rahasia123');
    await tester.tap(
      find.descendant(of: find.byType(Form).last, matching: find.text('Masuk')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Login demo berhasil!'), findsOneWidget);
  });
}
