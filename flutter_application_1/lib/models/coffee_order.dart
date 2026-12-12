import 'coffee_product.dart';

enum OrderStatus { pendingVerification, verified }

class CoffeeOrder {
  const CoffeeOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.items,
    required this.total,
    required this.createdAt,
    this.status = OrderStatus.pendingVerification,
    this.verifiedAt,
  });

  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final List<CartItem> items;
  final int total;
  final DateTime createdAt;
  final OrderStatus status;
  final DateTime? verifiedAt;

  DateTime? get estimatedDeliveryAt =>
      verifiedAt?.add(const Duration(minutes: 30));

  CoffeeOrder copyWith({OrderStatus? status, DateTime? verifiedAt}) =>
      CoffeeOrder(
        id: id,
        customerName: customerName,
        phone: phone,
        address: address,
        paymentMethod: paymentMethod,
        items: items,
        total: total,
        createdAt: createdAt,
        status: status ?? this.status,
        verifiedAt: verifiedAt ?? this.verifiedAt,
      );
}
