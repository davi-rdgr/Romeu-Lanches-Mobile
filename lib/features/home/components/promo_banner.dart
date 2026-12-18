import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/money.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/catalog/components/product_image.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/promotion.dart';
import 'package:romeu_lanches_mobile/features/catalog/view/product_details_page.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Card principal da home.
///
/// Com promoções cadastradas no painel: carrossel das que estão valendo, com o
/// preço cheio riscado (o desconto é aplicado pelo backend no pedido). Sem
/// promoção: destaque do item mais caro do cardápio, com o preço real.
class PromoBanner extends SignalWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = deps.catalogFullDependencies.catalog;
    final items = catalog.allItems.value;
    if (items.isEmpty) return const SizedBox.shrink();

    // Só as promoções cujo item está no cardápio (dá para abrir e pedir).
    final slides = [
      for (final promo in catalog.promotions.value)
        if (catalog.itemOf(promo) case final item?) (promo: promo, item: item),
    ];
    if (slides.isNotEmpty) return PromoCarousel(slides: slides);

    final highlight = items.reduce(
      (biggest, item) => item.price > biggest.price ? item : biggest,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openProductDetails(context, highlight),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE5361A), Color(0xFFFF6B00)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    highlight.name,
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: const Color(0XFFFFFFFF),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (highlight.description.isNotEmpty)
                    Text(
                      highlight.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFFFE2CC),
                      ),
                    ),
                  Text(
                    formatMoney(highlight.price),
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFFFD43B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // So visual: o toque e tratado pelo card inteiro.
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                    decoration: BoxDecoration(
                      color: const Color(0XFFFFFFFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Peça agora',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFE5361A),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Color(0xFFE5361A),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Mesma imagem das listagens: a da categoria do produto.
            SizedBox(
              width: 96,
              height: 96,
              child: ProductImage(imageUrl: highlight.categoryImageUrl),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carrossel das promoções: passa sozinho a cada 5 s e para quando o cliente
/// arrasta. Bolinhas embaixo mostram em qual está.
class PromoCarousel extends StatefulWidget {
  final List<({Promotion promo, MenuItem item})> slides;

  const PromoCarousel({super.key, required this.slides});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  static const _interval = Duration(seconds: 5);

  final _pages = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant PromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.slides.length) _index = 0;
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (widget.slides.length < 2) return;
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted || !_pages.hasClients) return;
      final next = (_index + 1) % widget.slides.length;
      _pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    return Column(
      children: [
        SizedBox(
          height: 176,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              // Arrastou com o dedo: reinicia a contagem para não pular logo.
              if (n.dragDetails != null) _restartTimer();
              return false;
            },
            child: PageView.builder(
              controller: _pages,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _PromoSlide(
                promo: slides[i].promo,
                onTap: () => openProductDetails(context, slides[i].item),
              ),
            ),
          ),
        ),
        if (slides.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? const Color(0xFFE5361A)
                        : const Color(0xFFEBD9C6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PromoSlide extends StatelessWidget {
  final Promotion promo;
  final VoidCallback onTap;

  const _PromoSlide({required this.promo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final subtitle = promo.description.isNotEmpty
        ? promo.description
        : promo.productName;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE5361A), Color(0xFFFF6B00)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD43B),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'PROMOÇÃO −${promo.discountPercent}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: const Color(0XFF7A2A00),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Encolhe para uma linha se faltar altura.
                  Flexible(
                    child: Text(
                      promo.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFFFE2CC),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        formatMoney(promo.promoPrice),
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFFD43B),
                        ),
                      ),
                      Text(
                        formatMoney(promo.originalPrice),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFFFE2CC),
                          decoration: TextDecoration.lineThrough,
                          decorationColor: const Color(0xFFFFE2CC),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: 96,
              height: 96,
              child: ProductImage(imageUrl: promo.imageUrl),
            ),
          ],
        ),
      ),
    );
  }
}
