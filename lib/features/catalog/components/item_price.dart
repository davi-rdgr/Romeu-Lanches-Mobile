import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/money.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';

/// Preço do item. Em promoção: o promocional em destaque e o cheio riscado.
class ItemPrice extends StatelessWidget {
  final MenuItem item;
  final double fontSize;
  final FontWeight weight;
  final Color color;

  const ItemPrice({
    super.key,
    required this.item,
    required this.fontSize,
    this.weight = FontWeight.w900,
    this.color = const Color(0xFFE5361A),
  });

  @override
  Widget build(BuildContext context) {
    final main = Text(
      formatMoney(item.effectivePrice),
      style: GoogleFonts.bricolageGrotesque(
        fontSize: fontSize,
        fontWeight: weight,
        color: color,
      ),
    );
    if (!item.hasPromo) return main;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        main,
        Text(
          formatMoney(item.price),
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize * 0.72,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8C6E5C),
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    );
  }
}
