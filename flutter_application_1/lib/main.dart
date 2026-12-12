import 'package:material_ui/material_ui.dart';

import 'data/coffee_products.dart';
import 'models/coffee_order.dart';
import 'models/coffee_product.dart';
import 'screens/buyer_orders_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/demo_auth.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/seller_dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KopiKitaApp());
}

class KopiKitaApp extends StatefulWidget {
  const KopiKitaApp({super.key});

  @override
  State<KopiKitaApp> createState() => _KopiKitaAppState();
}

class _KopiKitaAppState extends State<KopiKitaApp> {
  final List<CartItem> _cart = [];
  final ValueNotifier<List<CoffeeProduct>> _products =
      ValueNotifier<List<CoffeeProduct>>(coffeeProducts);
  final ValueNotifier<List<CoffeeOrder>> _orders =
      ValueNotifier<List<CoffeeOrder>>(const []);
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  int get _cartCount => _cart.fold(0, (total, item) => total + item.quantity);

  @override
  void dispose() {
    _products.dispose();
    _orders.dispose();
    super.dispose();
  }

  void _addProduct(CoffeeProduct product) {
    _products.value = List.unmodifiable([..._products.value, product]);
  }

  void _updateProduct(CoffeeProduct product) {
    _products.value = List.unmodifiable(
      _products.value
          .map((current) => current.id == product.id ? product : current)
          .toList(),
    );
  }

  void _deleteProduct(String productId) {
    _products.value = List.unmodifiable(
      _products.value.where((product) => product.id != productId).toList(),
    );
  }

  void _addToCart(CoffeeProduct product, String size, int quantity) {
    setState(() {
      final index = _cart.indexWhere(
        (item) => item.product.id == product.id && item.size == size,
      );
      if (index == -1) {
        _cart.add(CartItem(product: product, size: size, quantity: quantity));
      } else {
        _cart[index] = _cart[index].copyWith(
          quantity: _cart[index].quantity + quantity,
        );
      }
    });
  }

  void _changeQuantity(CartItem item, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _cart.removeWhere(
          (entry) =>
              entry.product.id == item.product.id && entry.size == item.size,
        );
        return;
      }
      final index = _cart.indexWhere(
        (entry) =>
            entry.product.id == item.product.id && entry.size == item.size,
      );
      if (index != -1) {
        _cart[index] = item.copyWith(quantity: quantity);
      }
    });
  }

  void _addOrder(CoffeeOrder order) {
    setState(() {
      _cart.clear();
      _orders.value = List.unmodifiable([..._orders.value, order]);
    });
  }

  void _verifyOrder(String orderId) {
    _orders.value = List.unmodifiable(
      _orders.value
          .map(
            (order) => order.id == orderId
                ? order.copyWith(
                    status: OrderStatus.verified,
                    verifiedAt: DateTime.now(),
                  )
                : order,
          )
          .toList(),
    );
  }

  void _openCart() {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => CartScreen(
          items: List.unmodifiable(_cart),
          onQuantityChanged: _changeQuantity,
          onCheckout: _openCheckout,
        ),
      ),
    );
  }

  void _openBuyerOrders() {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => BuyerOrdersScreen(orders: _orders),
      ),
    );
  }

  void _openCheckout(List<CartItem> items) {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => CheckoutScreen(
          items: items,
          total: items.fold(0, (total, item) => total + item.total),
          onOrderPlaced: _addOrder,
        ),
      ),
    );
  }

  void _openProduct(CoffeeProduct product) {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) =>
            ProductDetailScreen(product: product, onAddToCart: _addToCart),
      ),
    );
  }

  Future<void> _openLogin() async {
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    final account = await _navigatorKey.currentState!.push<DemoAccount>(
      MaterialPageRoute<DemoAccount>(builder: (context) => const LoginScreen()),
    );
    if (!mounted || account == null) return;

    if (account.role == UserRole.seller) {
      await _navigatorKey.currentState!.push<void>(
        MaterialPageRoute<void>(
          builder: (context) => SellerDashboardScreen(
            account: account,
            products: _products,
            orders: _orders,
            onVerifyOrder: _verifyOrder,
            onAddProduct: _addProduct,
            onUpdateProduct: _updateProduct,
            onDeleteProduct: _deleteProduct,
          ),
        ),
      );
      return;
    }

    _scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Login demo berhasil!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      title: 'KopiKita Coffee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ValueListenableBuilder<List<CoffeeProduct>>(
        valueListenable: _products,
        builder: (context, products, _) =>
            ValueListenableBuilder<List<CoffeeOrder>>(
              valueListenable: _orders,
              builder: (context, _, _) => HomeScreen(
                products: products,
                orders: _orders,
                cartCount: _cartCount,
                onOpenCart: _openCart,
                onOpenBuyerOrders: _openBuyerOrders,
                onLogin: _openLogin,
                onOpenProduct: _openProduct,
                onAddToCart: (product) => _addToCart(product, 'Medium', 1),
              ),
            ),
      ),
    );
  }
}
