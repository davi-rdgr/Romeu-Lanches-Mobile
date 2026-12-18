/// Produto do cardapio (`ProdutoResponse` da API).
class MenuItem {
  final String id;
  final String categoryId;
  final String categoryName;
  final String name;
  final String description;
  final double price;
  final bool available;

  /// Imagem propria do produto. Ainda vem da API, mas nao e mais exibida: a
  /// foto mostrada e a da categoria ([categoryImageUrl]).
  final String? imageUrl;

  /// `imagemUrl` da categoria do produto (imagem generica por categoria). So
  /// vem preenchida quando o produto sai de `/public/cardapio`; `null` cai no
  /// placeholder.
  final String? categoryImageUrl;
  final int order;

  /// Preço da promoção vigente (`precoPromocional`), ou `null` sem promoção.
  /// É informativo: quem aplica o desconto é o backend, no pedido.
  final double? promoPrice;

  bool get hasPromo => promoPrice != null && promoPrice! < price;

  /// O preço que vale agora (promocional quando houver).
  double get effectivePrice => hasPromo ? promoPrice! : price;

  /// Desconto da promoção em % (arredondado), ou `null` sem promoção.
  int? get discountPercent =>
      hasPromo ? (100 * (price - promoPrice!) / price).round() : null;

  const MenuItem({
    required this.id,
    required this.categoryId,
    this.categoryName = '',
    required this.name,
    this.description = '',
    required this.price,
    this.available = true,
    this.imageUrl,
    this.categoryImageUrl,
    this.order = 0,
    this.promoPrice,
  });

  factory MenuItem.fromJson(
    Map<String, dynamic> json, {
    String? categoryImageUrl,
  }) => MenuItem(
    id: json['id'] as String,
    categoryId: json['categoriaId'] as String,
    categoryName: json['categoriaNome'] as String? ?? '',
    name: json['nome'] as String,
    description: json['descricao'] as String? ?? '',
    price: (json['preco'] as num).toDouble(),
    available: json['disponivel'] as bool? ?? true,
    imageUrl: blankToNull(json['imagemUrl'] as String?),
    categoryImageUrl: blankToNull(categoryImageUrl),
    order: (json['ordem'] as num?)?.toInt() ?? 0,
    promoPrice: (json['precoPromocional'] as num?)?.toDouble(),
  );
}

/// URL vazia ou so com espacos vira `null` — o front trata as duas iguais.
String? blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
