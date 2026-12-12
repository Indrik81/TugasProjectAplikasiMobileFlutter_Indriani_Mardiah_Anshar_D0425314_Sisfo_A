import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../models/coffee_order.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';

class SellerOrderHistoryScreen extends StatelessWidget {
  const SellerOrderHistoryScreen({super.key, required this.orders});

  final ValueListenable<List<CoffeeOrder>> orders;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: ValueListenableBuilder<List<CoffeeOrder>>(
        valueListenable: orders,
        builder: (context, currentOrders, _) {
          if (currentOrders.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: AppTheme.coffee,
                      size: 52,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada riwayat pesanan',
                      style: TextStyle(
                        color: AppTheme.coffeeDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Pesanan dari pembeli akan tercatat di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'Arial',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final sortedOrders = [...currentOrders]
            ..sort(
              (first, second) => second.createdAt.compareTo(first.createdAt),
            );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: sortedOrders.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _OrderHistoryCard(order: sortedOrders[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.order});

  final CoffeeOrder order;

  @override
  Widget build(BuildContext context) {
    final isVerified = order.status == OrderStatus.verified;
    final date = order.createdAt;
    final orderNumber = order.id.length > 6
        ? order.id.substring(order.id.length - 6)
        : order.id;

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan #$orderNumber',
                    style: const TextStyle(
                      color: AppTheme.coffeeDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  avatar: Icon(
                    isVerified
                        ? Icons.verified_rounded
                        : Icons.pending_outlined,
                    size: 17,
                    color: isVerified ? Colors.green : AppTheme.coffee,
                  ),
                  label: Text(
                    isVerified ? 'Terverifikasi' : 'Menunggu verifikasi',
                    style: TextStyle(
                      color: isVerified
                          ? Colors.green.shade800
                          : AppTheme.coffee,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: isVerified
                      ? Colors.green.shade50
                      : const Color(0xFFF4EDE5),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day.toString().padLeft(2, '0')}/'
              '${date.month.toString().padLeft(2, '0')}/${date.year} · '
              '${date.hour.toString().padLeft(2, '0')}:'
              '${date.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(
                color: AppTheme.muted,
                fontFamily: 'Arial',
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            _detailRow('Pelanggan', order.customerName),
            _detailRow('Telepon', order.phone),
            _detailRow('Alamat', order.address),
            const Divider(height: 24),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.name} · ${item.size} × ${item.quantity}',
                        style: const TextStyle(
                          color: AppTheme.coffeeDark,
                          fontFamily: 'Arial',
                        ),
                      ),
                    ),
                    Text(
                      formatRupiah(item.total),
                      style: const TextStyle(
                        color: AppTheme.coffeeDark,
                        fontFamily: 'Arial',
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pembayaran · ${order.paymentMethod}',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontFamily: 'Arial',
                    ),
                  ),
                ),
                Text(
                  formatRupiah(order.total),
                  style: const TextStyle(
                    color: AppTheme.coffee,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.muted,
                fontFamily: 'Arial',
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.coffeeDark,
                fontFamily: 'Arial',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
