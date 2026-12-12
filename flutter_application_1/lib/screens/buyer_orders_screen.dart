import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../models/coffee_order.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';

class BuyerOrdersScreen extends StatelessWidget {
  const BuyerOrdersScreen({super.key, required this.orders});

  final ValueListenable<List<CoffeeOrder>> orders;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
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
                      'Belum ada pesanan',
                      style: TextStyle(
                        color: AppTheme.coffeeDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Pesananmu akan muncul di sini setelah checkout.',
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
                    _BuyerOrderCard(order: sortedOrders[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BuyerOrderCard extends StatelessWidget {
  const _BuyerOrderCard({required this.order});

  final CoffeeOrder order;

  @override
  Widget build(BuildContext context) {
    final isVerified = order.status == OrderStatus.verified;
    final date = order.createdAt;
    final estimatedDeliveryAt = order.estimatedDeliveryAt;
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isVerified
                    ? Colors.green.shade50
                    : const Color(0xFFF4EDE5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isVerified
                        ? Icons.check_circle_outline_rounded
                        : Icons.hourglass_top_rounded,
                    color: isVerified ? Colors.green.shade700 : AppTheme.coffee,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isVerified
                          ? 'Pesananmu sudah diverifikasi oleh penjual dan sedang diproses.'
                          : 'Pesananmu sedang menunggu verifikasi dari penjual.',
                      style: TextStyle(
                        color: isVerified
                            ? Colors.green.shade900
                            : AppTheme.coffeeDark,
                        fontFamily: 'Arial',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    color: AppTheme.coffee,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isVerified && estimatedDeliveryAt != null
                          ? 'Estimasi pengantaran: sekitar '
                                '${_formatDateTime(estimatedDeliveryAt)} '
                                '(±30 menit setelah verifikasi).'
                          : isVerified
                          ? 'Estimasi pengantaran sedang diperbarui.'
                          : 'Estimasi pengantaran sekitar 30–45 menit '
                                'setelah pesanan diverifikasi.',
                      style: const TextStyle(
                        color: AppTheme.coffeeDark,
                        fontFamily: 'Arial',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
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
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total pesanan',
                    style: TextStyle(
                      color: AppTheme.coffeeDark,
                      fontWeight: FontWeight.w700,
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

  String _formatDateTime(DateTime value) {
    final date =
        '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/${value.year}';
    final time =
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
    return '$date pukul $time';
  }
}
