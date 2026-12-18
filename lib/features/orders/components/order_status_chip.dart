import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/features/orders/data/order.dart';
import 'package:romeu_lanches_mobile/features/orders/data/order_enums.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  /// O texto de `PRONTO` e `CONCLUIDO` muda entre entrega e retirada.
  final DeliveryMethod deliveryMethod;

  const OrderStatusChip({
    super.key,
    required this.status,
    required this.deliveryMethod,
  });

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      OrderStatus.completed => (
        const Color(0xFFE3F7E9),
        const Color(0xFF1B9E54),
      ),
      OrderStatus.cancelled => (
        const Color(0xFFF0EAE4),
        const Color(0xFF7E6352),
      ),
      OrderStatus.awaitingPayment => (
        const Color(0xFFFFF3D6),
        const Color(0xFF8A6D1F),
      ),
      _ => (const Color(0xFFFFF1E8), const Color(0xFFE5361A)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.labelFor(deliveryMethod),
            maxLines: 1,
            softWrap: false,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
