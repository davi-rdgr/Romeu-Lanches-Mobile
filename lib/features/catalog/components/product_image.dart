import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';

/// Foto exibida para o produto — a imagem generica da categoria dele. A
/// `imagemUrl` da categoria e opcional no admin e a URL pode estar quebrada:
/// nos dois casos cai no placeholder (icone de lanche).
class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final double borderRadius;

  /// Botao "+" sobreposto no canto. Sem ele, a imagem e so imagem.
  final VoidCallback? onAdd;

  /// Selo de desconto ("-40%") no canto de cima, quando em promoção.
  final int? discountPercent;

  const ProductImage({
    super.key,
    this.imageUrl,
    this.borderRadius = 14,
    this.onAdd,
    this.discountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: url == null || url.isEmpty
              ? _fallback()
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, _) => const ColoredBox(
                    color: Color(0xFFF8E7D2),
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Brand.accent,
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (_, _, _) => _fallback(),
                ),
        ),
        if (discountPercent != null && discountPercent! > 0)
          Positioned(
            left: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD43B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '-$discountPercent%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Brand.ink,
                ),
              ),
            ),
          ),
        if (onAdd != null)
          Positioned(
            right: -6,
            bottom: -6,
            child: AddButton(onPressed: onAdd!),
          ),
      ],
    );
  }

  /// Sem foto: o lanche desenhado sobre um degradê creme → pêssego.
  Widget _fallback() => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFF1DF), Color(0xFFFBD9BC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: LayoutBuilder(
      builder: (_, constraints) => Center(
        child: Icon(
          Icons.lunch_dining_rounded,
          color: const Color(0xFFE89A6B),
          size: (constraints.biggest.shortestSide * 0.42).clamp(20.0, 96.0),
        ),
      ),
    ),
  );
}

/// "+" redondo com o gradiente da marca e aro branco (adicionar à sacola).
class AddButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;

  const AddButton({super.key, required this.onPressed, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Adicionar à sacola',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: Brand.gradient,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55E5361A),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }
}
