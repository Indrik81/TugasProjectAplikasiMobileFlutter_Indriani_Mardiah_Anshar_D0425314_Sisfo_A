import 'package:material_ui/material_ui.dart';

import '../models/coffee_order.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.items,
    required this.total,
    required this.onOrderPlaced,
  });

  final List<CartItem> items;
  final int total;
  final ValueChanged<CoffeeOrder> onOrderPlaced;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = 'QRIS';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionCard(
                      title: 'Informasi Pelanggan',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Nama pelanggan wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Nomor telepon',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 8
                                ? 'Masukkan nomor telepon yang valid'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressController,
                            minLines: 2,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Alamat pengiriman',
                              prefixIcon: Icon(Icons.location_on_outlined),
                              alignLabelWithHint: true,
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Alamat pengiriman wajib diisi'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Metode Pembayaran',
                      child: Column(
                        children: [
                          RadioGroup<String>(
                            groupValue: _paymentMethod,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _paymentMethod = value);
                              }
                            },
                            child: Column(
                              children: [
                                for (final method in [
                                  ('QRIS', Icons.qr_code_rounded),
                                  ('Bayar di Tempat', Icons.payments_outlined),
                                ])
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: method.$1,
                                    title: Text(
                                      method.$1,
                                      style: const TextStyle(
                                        color: AppTheme.coffeeDark,
                                        fontFamily: 'Arial',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    secondary: Icon(
                                      method.$2,
                                      color: AppTheme.coffee,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Ringkasan Pesanan',
                      child: Column(
                        children: [
                          for (final item in widget.items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.product.name} · ${item.size} × ${item.quantity}',
                                      style: const TextStyle(
                                        color: AppTheme.muted,
                                        fontFamily: 'Arial',
                                      ),
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(item.total),
                                    style: const TextStyle(
                                      color: AppTheme.coffeeDark,
                                      fontFamily: 'Arial',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const Divider(),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Total pembayaran',
                                  style: TextStyle(
                                    color: AppTheme.coffeeDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                formatRupiah(widget.total),
                                style: const TextStyle(
                                  color: AppTheme.coffee,
                                  fontFamily: 'Arial',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _placeOrder,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        'Buat Pesanan · ${formatRupiah(widget.total)}',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 17),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Card(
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
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.coffeeDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    widget.onOrderPlaced(
      CoffeeOrder(
        id: now.microsecondsSinceEpoch.toString(),
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        paymentMethod: _paymentMethod,
        items: List.unmodifiable(widget.items),
        total: widget.total,
        createdAt: now,
      ),
    );
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppTheme.coffee,
          size: 42,
        ),
        title: const Text('Pesanan berhasil dibuat!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Terima kasih, ${_nameController.text.trim()}. '
                'Pesanan demo kamu menggunakan $_paymentMethod.',
                style: const TextStyle(fontFamily: 'Arial'),
                textAlign: TextAlign.center,
              ),
              if (_paymentMethod == 'QRIS') ...[
                const SizedBox(height: 16),
                const Text(
                  'Scan kode QRIS berikut untuk melakukan pembayaran.',
                  style: TextStyle(
                    color: AppTheme.coffeeDark,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  child: Image.asset(
                    'assets/images/payment_qr.png',
                    key: const ValueKey('payment-qr-code'),
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
