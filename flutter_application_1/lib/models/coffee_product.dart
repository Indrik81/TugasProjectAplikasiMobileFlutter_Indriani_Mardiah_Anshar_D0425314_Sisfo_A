class CoffeeProduct {
  const CoffeeProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.longDescription,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String? longDescription;
  final int price;
  final double rating;
  final String imageUrl;

  String get fullDescription =>
      longDescription ?? '$description Dibuat segar oleh barista kami '
          'menggunakan biji kopi pilihan dan bahan berkualitas.';
}

class CartItem {
  const CartItem({
    required this.product,
    required this.size,
    required this.quantity,
  });

  final CoffeeProduct product;
  final String size;
  final int quantity;

  int get unitPrice => product.price + _sizePriceAdjustment;

  int get _sizePriceAdjustment => switch (size) {
        'Small' => -4000,
        'Large' => 8000,
        _ => 0,
      };

  int get total => unitPrice * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        size: size,
        quantity: quantity ?? this.quantity,
      );
}

String formatRupiah(int amount) {
  final digits = amount.toString();
  final formatted = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      formatted.write('.');
    }
    formatted.write(digits[index]);
  }
  return 'Rp$formatted';
}
