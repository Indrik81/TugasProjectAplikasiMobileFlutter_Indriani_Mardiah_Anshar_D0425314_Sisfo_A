import 'package:material_ui/material_ui.dart';

import '../models/coffee_product.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_image.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final CoffeeProduct product;
  final void Function(CoffeeProduct product, String size, int quantity)
      onAddToCart;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _selectedSize = 'Medium';
  int _quantity = 1;

  int get _price => widget.product.price +
      switch (_selectedSize) {
        'Small' => -4000,
        'Large' => 8000,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(wide ? 30 : 18),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: _image()),
                      const SizedBox(width: 38),
                      Expanded(flex: 5, child: _details()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _image(),
                      const SizedBox(height: 24),
                      _details(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _image() {
    return AspectRatio(
      aspectRatio: 1.08,
      child: CoffeeImage(
        imageUrl: widget.product.imageUrl,
        borderRadius: BorderRadius.circular(26),
      ),
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.category.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.accent,
            fontFamily: 'Arial',
            fontWeight: FontWeight.w700,
            fontSize: 11,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.product.name,
          style: const TextStyle(
            color: AppTheme.coffeeDark,
            fontSize: 34,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppTheme.accent, size: 20),
            const SizedBox(width: 4),
            Text(
              '${widget.product.rating.toStringAsFixed(1)}  ·  Favorit pelanggan',
              style: const TextStyle(
                color: AppTheme.muted,
                fontFamily: 'Arial',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          widget.product.fullDescription,
          style: const TextStyle(
            color: AppTheme.muted,
            fontFamily: 'Arial',
            height: 1.7,
          ),
        ),
        const SizedBox(height: 25),
        Text(
          formatRupiah(_price),
          style: const TextStyle(
            color: AppTheme.coffee,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            fontFamily: 'Arial',
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Pilih ukuran',
          style: TextStyle(
            color: AppTheme.coffeeDark,
            fontFamily: 'Arial',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          children: ['Small', 'Medium', 'Large'].map((size) {
            final selected = size == _selectedSize;
            return ChoiceChip(
              label: Text(size),
              selected: selected,
              onSelected: (_) => setState(() => _selectedSize = size),
              selectedColor: AppTheme.coffee,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppTheme.coffee,
                fontFamily: 'Arial',
              ),
              showCheckmark: false,
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        const Text(
          'Jumlah',
          style: TextStyle(
            color: AppTheme.coffeeDark,
            fontFamily: 'Arial',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            _quantityButton(
              icon: Icons.remove_rounded,
              onPressed: _quantity > 1
                  ? () => setState(() => _quantity--)
                  : null,
            ),
            SizedBox(
              width: 52,
              child: Text(
                '$_quantity',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.coffeeDark,
                  fontSize: 17,
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _quantityButton(
              icon: Icons.add_rounded,
              onPressed: () => setState(() => _quantity++),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              widget.onAddToCart(widget.product, _selectedSize, _quantity);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${widget.product.name} berhasil ditambahkan ke keranjang',
                  ),
                  action: SnackBarAction(
                    label: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('Tambah ke Keranjang · ${formatRupiah(_price * _quantity)}'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 17),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton.outlined(
      onPressed: onPressed,
      icon: Icon(icon),
      color: AppTheme.coffee,
    );
  }
}
