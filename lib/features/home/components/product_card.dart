import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/features/catalog/components/item_price.dart';
import 'package:romeu_lanches_mobile/features/catalog/components/product_image.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';

/// Card da vitrine "Mais pedidos": foto grande em cima, posição no ranking,
/// nome e preço, e o "+" da marca saindo da foto.
class ProductCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onAdd;
  final VoidCallback? onTap;

  /// Posição no ranking de vendas (1, 2, 3...); `null` fora do ranking.
  final int? rank;

  const ProductCard({
    super.key,
    required this.item,
    required this.onAdd,
    this.onTap,
    this.rank,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      child: DecoratedBox(
        // Sombra quente e difusa, sem contorno: o card "flutua" no creme.
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A5A2A10),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        ProductImage(
                          imageUrl: item.categoryImageUrl,
                          borderRadius: 15,
                          discountPercent: item.discountPercent,
                        ),
                        if (rank != null)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: _RankBadge(rank: rank!),
                          ),
                        Positioned(
                          right: 2,
                          bottom: -14,
                          child: AddButton(onPressed: onAdd, size: 34),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Brand.ink,
                          ),
                        ),
                        Text(
                          item.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Brand.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ItemPrice(item: item, fontSize: 17),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "#1", "#2"… em pílula escura sobre a foto.
class _RankBadge extends StatelessWidget {
  final int rank;
  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Brand.ink.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 12,
            color: Color(0xFFFFB347),
          ),
          const SizedBox(width: 3),
          Text(
            '#$rank',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
