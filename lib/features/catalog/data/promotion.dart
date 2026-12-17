import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';

/// Promoção vigente (`/public/promocoes`), mostrada no card principal.
class Promotion {
  final String id;
  final String productId;
  final String productName;
  final String title;
  final String description;
  final double originalPrice;
  final double promoPrice;
  final String? imageUrl;
  final DateTime? endsAt;

  const Promotion({
    required this.id,
    required this.productId,
    required this.productName,
    required this.title,
    this.description = '',
    required this.originalPrice,
    required this.promoPrice,
    this.imageUrl,
    this.endsAt,
  });

  int get discountPercent =>
      originalPrice <= 0 ? 0 : ((1 - promoPrice / originalPrice) * 100).round();

  factory Promotion.fromJson(Map<String, dynamic> json) => Promotion(
    id: json['id'] as String,
    productId: json['produtoId'] as String,
    productName: json['produtoNome'] as String? ?? '',
    title: json['titulo'] as String? ?? '',
    description: json['descricao'] as String? ?? '',
    originalPrice: (json['precoOriginal'] as num).toDouble(),
    promoPrice: (json['precoPromocional'] as num).toDouble(),
    imageUrl: blankToNull(json['imagemUrl'] as String?),
    endsAt: json['fim'] == null
        ? null
        : DateTime.tryParse(json['fim'] as String)?.toLocal(),
  );
}
