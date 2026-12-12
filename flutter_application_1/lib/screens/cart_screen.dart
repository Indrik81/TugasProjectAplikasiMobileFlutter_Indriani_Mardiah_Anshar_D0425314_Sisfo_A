import 'package:material_ui/material_ui.dart';

import '../models/coffee_product.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_image.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    required this.items,
    required this.onQuantityChanged,
    required this.onCheckout,
  });

  final List<CartItem> items;
  final void Function(CartItem item, int quantity) onQuantityChanged;
  final ValueChanged<List<CartItem>> onCheckout;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<CartItem> _items;

  List<CartItem> get items => _items;

  int get _total => items.fold(0, (total, item) => total + item.total);

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.items);
  }

  void _changeQuantity(CartItem item, int quantity) {
    setState(() {
      final index = _items.indexWhere(
        (entry) =>
            entry.product.id == item.product.id && entry.size == item.size,
      );
      if (index == -1) return;
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = item.copyWith(quantity: quantity);
      }
    });
    widget.onQuantityChanged(item, quantity);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Keranjang (${items.fold(0, (sum, item) => sum + item.quantity)})',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: items.isEmpty
              ? _emptyCart(context)
              : wide
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _cartItem(items[index]),
                            ),
                          ),
                          const SizedBox(width: 22),
                          Expanded(child: _summary(context)),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) =>
                                _cartItem(items[index]),
                          ),
                        ),
                        _summary(context),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _emptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: Color(0xFFEFE5D9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: AppTheme.coffee,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Keranjangmu masih kosong',
              style: TextStyle(
                fontSize: 22,
                color: AppTheme.coffeeDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Yuk, pilih kopi favorit untuk menemani harimu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, fontFamily: 'Arial'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Jelajahi Menu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartItem(CartItem item) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFECE5DB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 86,
              height: 86,
              child: CoffeeImage(
                imageUrl: item.product.imageUrl,
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(
                      color: AppTheme.coffeeDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Ukuran ${item.size}',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontFamily: 'Arial',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(item.unitPrice),
                    style: const TextStyle(
                      color: AppTheme.coffee,
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      _smallQuantityButton(
                        icon: Icons.remove_rounded,
                        onPressed: () => _changeQuantity(item, item.quantity - 1),
                      ),
                      SizedBox(
                        width: 35,
                        child: Text(
                          '${item.quantity}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Arial',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _smallQuantityButton(
                        icon: Icons.add_rounded,
                        onPressed: () => _changeQuantity(item, item.quantity + 1),
                      ),
                      const Spacer(),
                      Text(
                        formatRupiah(item.total),
                        style: const TextStyle(
                          color: AppTheme.coffeeDark,
                          fontFamily: 'Arial',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton.outlined(
        tooltip:
            icon == Icons.add_rounded ? 'Tambah jumlah' : 'Kurangi jumlah',
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(icon, size: 15),
        color: AppTheme.coffee,
      ),
    );
  }

  Widget _summary(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFECE5DB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                color: AppTheme.coffeeDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            _summaryRow('Subtotal', formatRupiah(_total)),
            const SizedBox(height: 8),
            _summaryRow('Biaya layanan', 'Gratis'),
            const Divider(height: 24),
            _summaryRow('Total', formatRupiah(_total), bold: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => widget.onCheckout(List.unmodifiable(items)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Lanjut ke Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: bold ? AppTheme.coffeeDark : AppTheme.muted,
              fontFamily: 'Arial',
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: bold ? AppTheme.coffee : AppTheme.coffeeDark,
            fontFamily: 'Arial',
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            fontSize: bold ? 17 : 14,
          ),
        ),
      ],
    );
  }
}
