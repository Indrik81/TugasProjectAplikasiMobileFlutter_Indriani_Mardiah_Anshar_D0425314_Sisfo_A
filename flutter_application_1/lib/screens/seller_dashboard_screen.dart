import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../data/coffee_products.dart';
import '../models/coffee_order.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';
import 'demo_auth.dart';
import 'seller_order_history_screen.dart';
import 'seller_orders_screen.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({
    super.key,
    required this.account,
    required this.products,
    required this.orders,
    required this.onVerifyOrder,
    required this.onAddProduct,
    required this.onUpdateProduct,
    required this.onDeleteProduct,
  });

  final DemoAccount account;
  final ValueListenable<List<CoffeeProduct>> products;
  final ValueListenable<List<CoffeeOrder>> orders;
  final ValueChanged<String> onVerifyOrder;
  final ValueChanged<CoffeeProduct> onAddProduct;
  final ValueChanged<CoffeeProduct> onUpdateProduct;
  final ValueChanged<String> onDeleteProduct;

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  final _scrollController = ScrollController();
  final _catalogSectionKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CoffeeProduct>>(
      valueListenable: widget.products,
      builder: (context, currentProducts, _) =>
          _buildDashboard(context, currentProducts),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    List<CoffeeProduct> currentProducts,
  ) {
    final account = widget.account;
    final categories = currentProducts
        .map((product) => product.category)
        .toSet();

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Menu penjual',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded),
          ),
        ),
        title: const Text('Dashboard Penjual'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Halo, ${account.name}',
                style: const TextStyle(
                  color: AppTheme.coffeeDark,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.account.email,
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontFamily: 'Arial',
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _summaryCard(
                    context,
                    icon: Icons.local_cafe_outlined,
                    label: 'Produk katalog',
                    value: '${currentProducts.length}',
                  ),
                  _summaryCard(
                    context,
                    icon: Icons.category_outlined,
                    label: 'Kategori',
                    value: '${categories.length}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<List<CoffeeOrder>>(
                valueListenable: widget.orders,
                builder: (context, currentOrders, _) {
                  final pendingCount = currentOrders
                      .where(
                        (order) =>
                            order.status == OrderStatus.pendingVerification,
                      )
                      .length;
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openOrders(context),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(
                        pendingCount == 0
                            ? 'Lihat Pesanan'
                            : 'Lihat Pesanan · $pendingCount menunggu verifikasi',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              Row(
                key: _catalogSectionKey,
                children: [
                  const Expanded(
                    child: Text(
                      'Katalog Toko',
                      style: TextStyle(
                        color: AppTheme.coffeeDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showProductForm(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah Produk'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFECE5DB)),
                ),
                child: currentProducts.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('Belum ada produk.')),
                      )
                    : Column(
                        children: [
                          for (
                            var index = 0;
                            index < currentProducts.length;
                            index++
                          ) ...[
                            if (index > 0) const Divider(height: 1, indent: 16),
                            _productRow(context, currentProducts[index]),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Mode demo: data katalog dan pesanan hanya tersimpan selama '
                'aplikasi berjalan dan belum terhubung ke backend.',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontFamily: 'Arial',
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.coffee),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.account.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.account.email,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                _scrollToTop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Kelola Produk'),
              onTap: () {
                Navigator.pop(context);
                _scrollTo(_catalogSectionKey);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline_rounded),
              title: const Text('Tambah Produk'),
              onTap: () {
                Navigator.pop(context);
                _showProductForm(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Pesanan Masuk'),
              onTap: () {
                Navigator.pop(context);
                _openOrders(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const Text('Riwayat Pesanan'),
              onTap: () {
                Navigator.pop(context);
                _openOrderHistory(context);
              },
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Keluar'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openOrders(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => SellerOrdersScreen(
          orders: widget.orders,
          onVerifyOrder: widget.onVerifyOrder,
        ),
      ),
    );
  }

  void _openOrderHistory(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => SellerOrderHistoryScreen(orders: widget.orders),
      ),
    );
  }

  void _scrollTo(GlobalKey sectionKey) {
    final sectionContext = sectionKey.currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 350),
      alignment: 0,
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showProductForm(
    BuildContext context, {
    CoffeeProduct? product,
  }) async {
    final result = await showDialog<CoffeeProduct>(
      context: context,
      builder: (context) => _ProductFormDialog(product: product),
    );
    if (result == null || !context.mounted) return;

    if (product == null) {
      widget.onAddProduct(result);
    } else {
      widget.onUpdateProduct(result);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          product == null
              ? 'Produk berhasil ditambahkan.'
              : 'Produk berhasil diperbarui.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CoffeeProduct product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('Produk "${product.name}" akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    widget.onDeleteProduct(product.id);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Produk berhasil dihapus.')));
  }

  Widget _summaryCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final width = (MediaQuery.sizeOf(context).width - 64).clamp(180.0, 480.0);

    return SizedBox(
      width: width,
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFECE5DB)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.coffee, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'Arial',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppTheme.coffeeDark,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productRow(BuildContext context, CoffeeProduct product) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFF4EDE5),
        child: Icon(Icons.local_cafe_outlined, color: AppTheme.coffee),
      ),
      title: Text(
        product.name,
        style: const TextStyle(
          color: AppTheme.coffeeDark,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        product.category,
        style: const TextStyle(color: AppTheme.muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(product.price),
            style: const TextStyle(
              color: AppTheme.coffee,
              fontWeight: FontWeight.w700,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi produk ${product.name}',
            onSelected: (action) {
              if (action == 'edit') {
                _showProductForm(context, product: product);
              } else if (action == 'delete') {
                _confirmDelete(context, product);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit produk'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline_rounded),
                  title: Text('Hapus produk'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({this.product});

  final CoffeeProduct? product;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name);
    _categoryController = TextEditingController(text: product?.category);
    _descriptionController = TextEditingController(text: product?.description);
    _priceController = TextEditingController(
      text: product == null ? '' : '${product.price}',
    );
    _imageUrlController = TextEditingController(
      text: product?.imageUrl ?? coffeeProducts.first.imageUrl,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Tambah Produk' : 'Edit Produk'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _textField(controller: _nameController, label: 'Nama produk'),
                const SizedBox(height: 12),
                _textField(controller: _categoryController, label: 'Kategori'),
                const SizedBox(height: 12),
                _textField(
                  controller: _descriptionController,
                  label: 'Deskripsi',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _priceController,
                  label: 'Harga (Rp)',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final price = int.tryParse(value?.trim() ?? '');
                    if (price == null || price <= 0) {
                      return 'Masukkan harga lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _imageUrlController,
                  label: 'URL gambar',
                  keyboardType: TextInputType.url,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.product == null ? 'Tambah' : 'Simpan'),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator:
          validator ??
          (value) => value == null || value.trim().isEmpty
              ? '$label wajib diisi'
              : null,
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final product = widget.product;
    Navigator.pop(
      context,
      CoffeeProduct(
        id: product?.id ?? 'product-${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        rating: product?.rating ?? 4.8,
        imageUrl: _imageUrlController.text.trim(),
      ),
    );
  }
}
