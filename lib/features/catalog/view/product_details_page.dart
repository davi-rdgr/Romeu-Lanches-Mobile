import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/components/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/app_text_field.dart';
import 'package:romeu_lanches_mobile/components/money.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/core/network/api_exception.dart';
import 'package:romeu_lanches_mobile/features/cart/components/cart_toast.dart';
import 'package:romeu_lanches_mobile/features/catalog/components/item_price.dart';
import 'package:romeu_lanches_mobile/features/catalog/components/product_image.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/add_on.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';

Future<void> openProductDetails(BuildContext context, MenuItem product) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ProductDetailsPage(product: product)),
  );
}

/// Detalhes do produto: foto, descricao, adicionais da categoria, observacao e
/// quantidade. E aqui que a linha do carrinho e montada — o botao "+" da
/// listagem e so um atalho para "uma unidade, sem adicionais".
class ProductDetailsPage extends StatefulWidget {
  final MenuItem product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final _noteController = TextEditingController();
  final _selectedAddOnIds = <String>{};

  List<AddOn> _addOns = const [];
  bool _isLoadingAddOns = true;
  String? _addOnsError;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _loadAddOns();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadAddOns() async {
    setState(() {
      _isLoadingAddOns = true;
      _addOnsError = null;
    });
    try {
      final result = await deps.catalogFullDependencies.catalog.addOnsFor(
        widget.product.id,
      );
      if (!mounted) return;
      setState(() {
        _addOns = result;
        _isLoadingAddOns = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _addOnsError = error.displayMessage;
        _isLoadingAddOns = false;
      });
    }
  }

  List<AddOn> get _selectedAddOns =>
      _addOns.where((addOn) => _selectedAddOnIds.contains(addOn.id)).toList();

  double get _unitPrice =>
      widget.product.effectivePrice +
      _selectedAddOns.fold(0.0, (sum, addOn) => sum + addOn.price);

  double get _total => _unitPrice * _quantity;

  void _addToCart() {
    deps.cartFullDependencies.cart.addItem(
      product: widget.product,
      quantity: _quantity,
      addOns: _selectedAddOns,
      note: _noteController.text,
    );
    // O toast entra no overlay do Navigator raiz, entao sobrevive ao pop — mas
    // precisa ser inserido antes, com o context ainda ativo.
    showAddedToast(
      context,
      itemName: _quantity > 1
          ? '${_quantity}x ${widget.product.name}'
          : widget.product.name,
    );
    Navigator.of(context).pop();
  }

  void _toggle(AddOn addOn) => setState(() {
    if (!_selectedAddOnIds.remove(addOn.id)) _selectedAddOnIds.add(addOn.id);
  });

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Brand.cream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Brand.cream,
            surfaceTintColor: Colors.transparent,
            leading: const Padding(
              padding: EdgeInsets.all(8),
              child: AppBackButton(overImage: true),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(
                    imageUrl: product.categoryImageUrl,
                    borderRadius: 0,
                  ),
                  // Escurece de leve o topo: a seta de voltar fica legível em
                  // qualquer foto.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment(0, -0.3),
                        colors: [Color(0x33000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Folha creme com cantos arredondados subindo sobre a foto.
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(26),
              child: Container(
                height: 26,
                decoration: const BoxDecoration(
                  color: Brand.cream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (product.categoryName.isNotEmpty)
                        _Pill(
                          text: product.categoryName,
                          background: Brand.tint,
                          color: Brand.accent,
                        ),
                      if (product.discountPercent != null) ...[
                        const SizedBox(width: 6),
                        _Pill(
                          text: 'PROMOÇÃO -${product.discountPercent}%',
                          background: const Color(0xFFFFD43B),
                          color: Brand.ink,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.name,
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      color: Brand.ink,
                    ),
                  ),
                  if (product.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: Brand.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ItemPrice(item: product, fontSize: 26),
                      if (product.hasPromo) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F7E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Economize ${formatMoney(product.price - product.effectivePrice)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1B9E54),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!product.available) ...[
                    const SizedBox(height: 12),
                    _unavailableBanner(),
                  ],
                  const SizedBox(height: 20),
                  _addOnsSection(),
                  _card(
                    icon: Icons.edit_note_rounded,
                    title: 'Alguma observação?',
                    trailing: const _Pill(
                      text: 'Opcional',
                      background: Color(0xFFF3E4D2),
                      color: Brand.muted,
                    ),
                    child: AppTextField(
                      controller: _noteController,
                      hintText: 'Ex.: sem cebola, molho à parte, bem passado',
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _bottomBar(product),
    );
  }

  /// Barra fixa: quantidade à esquerda e o botão com o total à direita.
  Widget _bottomBar(MenuItem product) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A2A1810),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              if (product.available) ...[_stepper(), const SizedBox(width: 12)],
              Expanded(
                child: FilledButton(
                  clipBehavior: Clip.antiAlias,
                  onPressed: product.available ? _addToCart : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: Colors.transparent,
                    backgroundBuilder: Brand.buttonBackground,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: product.available
                      ? Row(
                          children: [
                            Text(
                              'Adicionar',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              formatMoney(_total),
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'Produto indisponível',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepper() {
    Widget button(IconData icon, VoidCallback? onTap) => InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(
        width: 38,
        height: 54,
        child: Icon(
          icon,
          size: 20,
          color: onTap == null ? Brand.disabled : Brand.accent,
        ),
      ),
    );
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4EA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF6E2CF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(
            Icons.remove_rounded,
            _quantity > 1 ? () => setState(() => _quantity--) : null,
          ),
          SizedBox(
            width: 22,
            child: Text(
              '$_quantity',
              textAlign: TextAlign.center,
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Brand.ink,
              ),
            ),
          ),
          button(Icons.add_rounded, () => setState(() => _quantity++)),
        ],
      ),
    );
  }

  /// Seção em card branco com ícone, título e um selo opcional.
  Widget _card({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x145A2A10),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Brand.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Brand.ink,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Brand.muted,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _unavailableBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Brand.tint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, size: 16, color: Brand.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Esse item está fora do cardápio agora.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Brand.accent,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _addOnsSection() {
    if (_isLoadingAddOns) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 14),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Brand.accent,
            ),
          ),
        ),
      );
    }

    if (_addOnsError != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Não foi possível carregar os adicionais.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Brand.muted,
                ),
              ),
            ),
            TextButton(
              onPressed: _loadAddOns,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }

    if (_addOns.isEmpty) return const SizedBox.shrink();

    final count = _selectedAddOnIds.length;
    return _card(
      icon: Icons.add_circle_outline_rounded,
      title: 'Adicionais',
      subtitle: 'Escolha quantos quiser',
      trailing: _Pill(
        text: count == 0
            ? 'Opcional'
            : '$count escolhido${count > 1 ? 's' : ''}',
        background: count == 0 ? const Color(0xFFF3E4D2) : Brand.tint,
        color: count == 0 ? Brand.muted : Brand.accent,
      ),
      child: Column(children: [for (final addOn in _addOns) _addOnRow(addOn)]),
    );
  }

  Widget _addOnRow(AddOn addOn) {
    final selected = _selectedAddOnIds.contains(addOn.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? const Color(0xFFFFF1E6) : const Color(0xFFFCF7F1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _toggle(addOn),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? const Color(0xFFF7B48A) : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: selected ? Brand.gradient : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: selected
                        ? null
                        : Border.all(color: Brand.disabled, width: 1.5),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    addOn.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Brand.ink,
                    ),
                  ),
                ),
                Text(
                  '+ ${formatMoney(addOn.price)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: selected ? Brand.accent : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selo arredondado de texto curto (categoria, promoção, "Opcional").
class _Pill extends StatelessWidget {
  final String text;
  final Color background;
  final Color color;

  const _Pill({
    required this.text,
    required this.background,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: color,
        ),
      ),
    );
  }
}
