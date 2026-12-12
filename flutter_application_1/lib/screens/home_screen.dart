import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../models/coffee_order.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_image.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.products,
    required this.orders,
    required this.cartCount,
    required this.onOpenCart,
    required this.onOpenBuyerOrders,
    required this.onLogin,
    required this.onOpenProduct,
    required this.onAddToCart,
  });

  final List<CoffeeProduct> products;
  final ValueListenable<List<CoffeeOrder>> orders;
  final int cartCount;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenBuyerOrders;
  final VoidCallback onLogin;
  final ValueChanged<CoffeeProduct> onOpenProduct;
  final ValueChanged<CoffeeProduct> onAddToCart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _topKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _contactKey = GlobalKey();
  final _productsKey = GlobalKey();
  final _searchController = TextEditingController();
  final _promoController = PageController(viewportFraction: 1);
  final _contactFormKey = GlobalKey<FormState>();
  final _contactNameController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactMessageController = TextEditingController();
  final Set<String> _favorites = {};
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  int _currentPromo = 0;
  int _selectedMobileNavIndex = 0;
  Timer? _promoTimer;

  static const _categories = [
    'Semua',
    'Espresso',
    'Americano',
    'Cappuccino',
    'Latte',
    'Matcha',
    'Non-Coffee',
  ];

  static const _promos = [
    _Promo(
      label: 'KOPI FAVORIT, HARGA SPESIAL',
      title: 'Diskon 20% untuk tegukan pertamamu',
      description: 'Nikmati semua minuman pilihan. Berlaku setiap hari!',
      code: 'KOPIKITA20',
      image: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?auto=format&fit=crop&w=1400&q=85',
    ),
    _Promo(
      label: 'AJAK TEMAN NGOPI',
      title: 'Buy 1 Get 1 Free',
      description: 'Beli satu minuman, satu lagi untuk teman terbaikmu.',
      code: 'TEMANNGOPI',
      image: 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=1400&q=85',
    ),
    _Promo(
      label: 'PAKET HANGAT HARI INI',
      title: 'Kopi & pastry, pasangan sempurna',
      description: 'Paket kopi dan pastry mulai dari Rp32.000.',
      code: 'PAKETHEMAT',
      image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=1400&q=85',
    ),
    _Promo(
      label: 'KHUSUS KAMU YANG BARU',
      title: 'Diskon 15% pelanggan baru',
      description: 'Pesanan pertama terasa lebih istimewa bersama kami.',
      code: 'HAIKOPIKITA',
      image: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=1400&q=85',
    ),
  ];

  List<CoffeeProduct> get _filteredProducts {
    return widget.products.where((product) {
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_promoController.hasClients) return;
      final nextPage = (_currentPromo + 1) % _promos.length;
      _promoController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoController.dispose();
    _searchController.dispose();
    _contactNameController.dispose();
    _contactEmailController.dispose();
    _contactMessageController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
      alignment: 0.04,
    );
  }

  void _submitContactForm() {
    if (!_contactFormKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terima kasih! Pesan kamu sudah kami terima.'),
      ),
    );
    _contactFormKey.currentState!.reset();
    _contactNameController.clear();
    _contactEmailController.clear();
    _contactMessageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SelectionArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(wide)),
                SliverToBoxAdapter(child: _buildHero(wide)),
                SliverToBoxAdapter(child: _buildPromotions(wide)),
                SliverToBoxAdapter(child: _buildProducts(wide)),
                SliverToBoxAdapter(child: _buildSpecialOffer(wide)),
                SliverToBoxAdapter(child: _buildAbout(wide)),
                SliverToBoxAdapter(child: _buildContact(wide)),
                SliverToBoxAdapter(child: _buildFooter(wide)),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 760
          ? _buildMobileNavigation()
          : null,
    );
  }

  Widget _buildHeader(bool wide) {
    return ColoredBox(
      key: _topKey,
      color: AppTheme.cream,
      child: _content(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 14,
            horizontal: wide ? 6 : 18,
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => _scrollTo(_topKey),
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.coffee,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.coffee_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KopiKita',
                          style: TextStyle(
                            color: AppTheme.coffeeDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'COFFEE & GOOD MOOD',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontFamily: 'Arial',
                            fontSize: 8,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (wide) ...[
                _navButton('Beranda', () => _scrollTo(_topKey), selected: true),
                _navButton('Menu', () => _scrollTo(_productsKey)),
                _navButton('About', () => _scrollTo(_aboutKey)),
                _navButton('Contact', () => _scrollTo(_contactKey)),
                const SizedBox(width: 8),
              ],
              IconButton(
                tooltip: 'Status pesanan',
                onPressed: widget.onOpenBuyerOrders,
                icon: ValueListenableBuilder<List<CoffeeOrder>>(
                  valueListenable: widget.orders,
                  builder: (context, orders, _) {
                    final verifiedCount = orders
                        .where((order) => order.status == OrderStatus.verified)
                        .length;
                    return Badge(
                      isLabelVisible: verifiedCount > 0,
                      label: Text('$verifiedCount'),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppTheme.coffeeDark,
                      ),
                    );
                  },
                ),
              ),
              IconButton(
                tooltip: 'Keranjang belanja',
                onPressed: widget.onOpenCart,
                icon: Badge(
                  isLabelVisible: widget.cartCount > 0,
                  label: Text('${widget.cartCount}'),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppTheme.coffeeDark,
                  ),
                ),
              ),
              if (wide)
                FilledButton(
                  onPressed: widget.onLogin,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                  ),
                  child: const Text('Masuk'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileNavigation() {
    return BottomNavigationBar(
      currentIndex: _selectedMobileNavIndex,
      onTap: (index) {
        if (index == 4) {
          widget.onLogin();
          return;
        }
        setState(() => _selectedMobileNavIndex = index);
        _scrollTo([_topKey, _productsKey, _aboutKey, _contactKey][index]);
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppTheme.coffee,
      unselectedItemColor: AppTheme.muted,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_cafe_outlined),
          activeIcon: Icon(Icons.local_cafe_rounded),
          label: 'Menu',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.info_outline_rounded),
          activeIcon: Icon(Icons.info_rounded),
          label: 'About',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.mail_outline_rounded),
          activeIcon: Icon(Icons.mail_rounded),
          label: 'Contact',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Akun',
          tooltip: 'Masuk / Daftar',
        ),
      ],
    );
  }

  Widget _navButton(
    String label,
    VoidCallback onPressed, {
    bool selected = false,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: selected ? AppTheme.coffee : AppTheme.muted,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          fontFamily: 'Arial',
        ),
      ),
    );
  }

  Widget _buildHero(bool wide) {
    return _content(
      child: Padding(
        padding: EdgeInsets.fromLTRB(wide ? 6 : 18, 12, wide ? 6 : 18, 18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 390),
          decoration: BoxDecoration(
            color: const Color(0xFFE9DED0),
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CoffeeImage(
                  imageUrl: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?auto=format&fit=crop&w=1800&q=90',
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.coffeeDark.withValues(alpha: 0.92),
                        AppTheme.coffeeDark.withValues(alpha: 0.68),
                        AppTheme.coffeeDark.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(wide ? 54 : 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Text(
                            'KOPI PILIHAN, DIBUAT DENGAN HATI',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Arial',
                              fontSize: 10,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Nikmati Setiap Tegukan, Temukan Kebahagiaan.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: wide ? 50 : 38,
                            height: 1.12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Dari biji kopi terbaik hingga secangkir hangat di tanganmu. '
                          'Temukan jeda kecil yang membuat harimu lebih berarti.',
                          style: TextStyle(
                            color: Color(0xFFF2E9DF),
                            fontFamily: 'Arial',
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 26),
                        FilledButton.icon(
                          onPressed: () => _scrollTo(_productsKey),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: const Text('Pesan Sekarang'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (wide)
                Positioned(
                  bottom: 28,
                  right: 32,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.star_rounded, color: AppTheme.accent),
                        SizedBox(width: 8),
                        Text(
                          '4.9/5',
                          style: TextStyle(
                            color: AppTheme.coffeeDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'dari pecinta kopi',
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromotions(bool wide) {
    return _content(
      child: Padding(
        padding: EdgeInsets.fromLTRB(wide ? 6 : 18, 38, wide ? 6 : 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(
              eyebrow: 'PENAWARAN TERBATAS',
              title: 'Ada yang spesial untukmu',
              subtitle:
                  'Temukan promo seru dan nikmati momen ngopi lebih hemat.',
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: wide ? 260 : 270,
              child: PageView.builder(
                controller: _promoController,
                itemCount: _promos.length,
                onPageChanged: (index) => setState(() => _currentPromo = index),
                itemBuilder: (context, index) =>
                    _promoBanner(_promos[index], wide),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _promos.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentPromo == index ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _currentPromo == index
                        ? AppTheme.coffee
                        : const Color(0xFFD8CEC1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _promoBanner(_Promo promo, bool wide) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: CoffeeImage(imageUrl: promo.image)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.coffeeDark.withValues(alpha: 0.90),
                    AppTheme.coffeeDark.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 30 : 23),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 530),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    promo.label,
                    style: const TextStyle(
                      color: Color(0xFFF2C695),
                      fontFamily: 'Arial',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    promo.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 30 : 25,
                      height: 1.18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    promo.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Arial',
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(promo.title),
                        content: Text(
                          '${promo.description}\n\nGunakan kode ${promo.code} '
                          'saat memesan di toko.',
                          style: const TextStyle(fontFamily: 'Arial'),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Mengerti'),
                          ),
                        ],
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: const Text('Lihat Promo'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProducts(bool wide) {
    return ColoredBox(
      key: _productsKey,
      color: const Color(0xFFF4EFE7),
      child: _content(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 6 : 18,
            vertical: 48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeading(
                eyebrow: 'DIBUAT SEGAR SETIAP HARI',
                title: 'Temukan kopi favoritmu',
                subtitle: 'Satu tegukan kecil, banyak cerita baik.',
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Cari kopi favorit...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 43,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                      selectedColor: AppTheme.coffee,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.coffee,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Arial',
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppTheme.coffee
                            : const Color(0xFFE7DDD1),
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1000
                      ? 4
                      : constraints.maxWidth >= 650
                      ? 3
                      : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredProducts.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 290,
                    ),
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return ProductCard(
                        product: product,
                        isFavorite: _favorites.contains(product.id),
                        onFavorite: () => setState(() {
                          if (!_favorites.add(product.id)) {
                            _favorites.remove(product.id);
                          }
                        }),
                        onTap: () => widget.onOpenProduct(product),
                        onAdd: () {
                          widget.onAddToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${product.name} ditambahkan ke keranjang',
                              ),
                              duration: const Duration(seconds: 2),
                              action: SnackBarAction(
                                label: 'Lihat',
                                onPressed: widget.onOpenCart,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
              if (_filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(
                    child: Text(
                      'Produk tidak ditemukan. Coba kata kunci lain.',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialOffer(bool wide) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    final latte = widget.products.firstWhere(
      (product) => product.id == 'latte',
      orElse: () => widget.products.first,
    );
    final bundle = CoffeeProduct(
      id: 'latte-pastry-bundle',
      name: 'Paket Latte & pastry',
      category: 'Promo',
      description: 'Latte lembut dan pastry pilihan.',
      price: 32000,
      rating: 4.9,
      imageUrl: latte.imageUrl,
    );
    return _content(
      child: Padding(
        padding: EdgeInsets.fromLTRB(wide ? 6 : 18, 46, wide ? 6 : 18, 24),
        child: Container(
          padding: EdgeInsets.all(wide ? 24 : 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEEE3D5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth > 640;
              final image = ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: horizontal ? 280 : double.infinity,
                  height: horizontal ? 220 : 190,
                  child: CoffeeImage(imageUrl: latte.imageUrl),
                ),
              );
              final details = Padding(
                padding: EdgeInsets.all(horizontal ? 26 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'PROMO SPESIAL MINGGU INI',
                        style: TextStyle(
                          color: AppTheme.coffee,
                          fontSize: 9,
                          fontFamily: 'Arial',
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Paket Latte & pastry',
                      style: TextStyle(
                        color: AppTheme.coffeeDark,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Satu latte lembut dan pastry pilihan untuk menemani harimu.',
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'Arial',
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text(
                          'Rp42.000',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontFamily: 'Arial',
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatRupiah(32000),
                          style: const TextStyle(
                            color: AppTheme.coffee,
                            fontFamily: 'Arial',
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    FilledButton(
                      onPressed: () {
                        widget.onAddToCart(bundle);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Paket Latte & pastry ditambahkan ke keranjang.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Pesan Paket'),
                    ),
                  ],
                ),
              );
              return horizontal
                  ? Row(
                      children: [
                        image,
                        Expanded(child: details),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [image, details],
                    );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAbout(bool wide) {
    return ColoredBox(
      key: _aboutKey,
      color: Colors.white,
      child: _content(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 6 : 18,
            vertical: 56,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth > 760;
              final photo = ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: horizontal
                      ? constraints.maxWidth * 0.47
                      : double.infinity,
                  height: horizontal ? 380 : 250,
                  child: const CoffeeImage(
                    imageUrl: 'https://images.unsplash.com/photo-1445116572660-236099ec97a0?auto=format&fit=crop&w=1200&q=85',
                  ),
                ),
              );
              final copy = Padding(
                padding: EdgeInsets.only(left: horizontal ? 44 : 0, top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeading(
                      eyebrow: 'CERITA KAMI',
                      title: 'Kopi yang menyatukan cerita',
                      subtitle: 'KopiKita lahir dari keyakinan sederhana: secangkir kopi yang baik bisa membuat hari terasa lebih dekat.',
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sejak 2018, kami bekerja bersama petani lokal untuk memilih biji terbaik, menyangrainya dengan cermat, dan menyajikannya dengan sepenuh hati. Di KopiKita, setiap cangkir punya cerita tentang orang-orang dan tempat yang membuatnya istimewa.',
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'Arial',
                        height: 1.65,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: const [
                        _ValuePill(
                          icon: Icons.eco_outlined,
                          title: 'Biji lokal pilihan',
                        ),
                        _ValuePill(
                          icon: Icons.favorite_border_rounded,
                          title: 'Dibuat dengan hati',
                        ),
                        _ValuePill(
                          icon: Icons.groups_2_outlined,
                          title: 'Ruang untuk semua',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Visi kami: menghadirkan kopi berkualitas yang mendukung komunitas lokal. Misi kami: menyajikan rasa terbaik dengan layanan hangat dan berkelanjutan.',
                      style: TextStyle(
                        color: AppTheme.coffee,
                        fontFamily: 'Arial',
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              );
              return horizontal
                  ? Row(
                      children: [
                        photo,
                        Expanded(child: copy),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [photo, const SizedBox(height: 28), copy],
                    );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContact(bool wide) {
    return ColoredBox(
      key: _contactKey,
      color: AppTheme.cream,
      child: _content(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 6 : 18,
            vertical: 56,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth > 730;
              final contactInfo = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeading(
                    eyebrow: 'KAMI SENANG MENDENGAR DARIMU',
                    title: 'Mari ngobrol',
                    subtitle: 'Ada pertanyaan atau ingin menyapa? Tim kami siap membantu.',
                  ),
                  const SizedBox(height: 24),
                  const _ContactLine(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat',
                    value: 'Jl. Kopi Nusantara No. 18, Bandung',
                  ),
                  const _ContactLine(
                    icon: Icons.phone_outlined,
                    title: 'WhatsApp',
                    value: '+62 812-3456-7890',
                  ),
                  const _ContactLine(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    value: 'halo@kopikitacoffee.id',
                  ),
                  const _ContactLine(
                    icon: Icons.camera_alt_outlined,
                    title: 'Instagram',
                    value: '@kopikitacoffee',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: [
                      _socialButton(Icons.camera_alt_outlined, 'Instagram'),
                      _socialButton(Icons.facebook_rounded, 'Facebook'),
                    ],
                  ),
                ],
              );
              final contactForm = Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: Color(0xFFECE5DB)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _contactFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kirim pesan',
                          style: TextStyle(
                            fontSize: 22,
                            color: AppTheme.coffeeDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _contactNameController,
                          decoration: const InputDecoration(labelText: 'Nama'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _contactEmailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: (value) {
                            if (value == null || !value.contains('@')) {
                              return 'Masukkan email yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _contactMessageController,
                          minLines: 3,
                          maxLines: 4,
                          decoration: const InputDecoration(labelText: 'Pesan'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Pesan wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _submitContactForm,
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: const Text('Kirim Pesan'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return horizontal
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: contactInfo),
                        const SizedBox(width: 32),
                        Expanded(child: contactForm),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        contactInfo,
                        const SizedBox(height: 26),
                        contactForm,
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }

  Widget _socialButton(IconData icon, String label) {
    return OutlinedButton.icon(
      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ikuti KopiKita di $label: @kopikitacoffee')),
      ),
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }

  Widget _buildFooter(bool wide) {
    return ColoredBox(
      color: AppTheme.coffeeDark,
      child: _content(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 6 : 18,
            vertical: 23,
          ),
          child: const Row(
            children: [
              Icon(Icons.coffee_rounded, color: Color(0xFFE0B68A)),
              SizedBox(width: 9),
              Text(
                'KopiKita Coffee',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              Spacer(),
              Flexible(
                child: Text(
                  '© 2025 KopiKita. Dibuat dengan sepenuh hati.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Color(0xFFD1C3B6),
                    fontFamily: 'Arial',
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content({required Widget child}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: child,
      ),
    );
  }

  Widget _sectionHeading({
    required String eyebrow,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: AppTheme.accent,
            fontFamily: 'Arial',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.coffeeDark,
            fontSize: 29,
            height: 1.16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.muted,
            fontFamily: 'Arial',
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _Promo {
  const _Promo({
    required this.label,
    required this.title,
    required this.description,
    required this.code,
    required this.image,
  });

  final String label;
  final String title;
  final String description;
  final String code;
  final String image;
}

class _ValuePill extends StatelessWidget {
  const _ValuePill({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.accent, size: 17),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.coffee,
            fontFamily: 'Arial',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEFE5D9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.coffee, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.coffeeDark,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Arial',
                    fontSize: 13,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontFamily: 'Arial',
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
