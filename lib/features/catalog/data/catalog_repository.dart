import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/add_on.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_category.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/promotion.dart';

/// Cardapio publico — nenhuma dessas rotas precisa de token, entao o cliente
/// nao logado navega no menu inteiro.
class CatalogRepository {
  final ApiClient _api;

  const CatalogRepository(this._api);

  Future<List<MenuCategory>> fetchMenu() async {
    final json = await _api.get('/public/cardapio');
    final categorias = (json as Map<String, dynamic>)['categorias'] as List?;
    return (categorias ?? const [])
        .cast<Map<String, dynamic>>()
        .map(MenuCategory.fromJson)
        .toList(growable: false);
  }

  /// Devolve o produto mesmo indisponivel ou de categoria inativa — util quando
  /// o cliente abre um item que saiu do cardapio.
  Future<MenuItem> fetchProduct(String id) async {
    final json = await _api.get('/public/produtos/$id');
    return MenuItem.fromJson(json as Map<String, dynamic>);
  }

  /// Promoções vigentes, na ordem do painel. Backend sem a rota responde 404.
  Future<List<Promotion>> fetchPromotions() async {
    final json = await _api.get('/public/promocoes');
    return (json as List)
        .cast<Map<String, dynamic>>()
        .map(Promotion.fromJson)
        .toList(growable: false);
  }

  /// Ids dos produtos mais vendidos de verdade (pedidos concluídos dos últimos
  /// 30 dias), do mais vendido para o menos. Backend antigo responde 404.
  Future<List<String>> fetchBestSellerIds() async {
    final json = await _api.get('/public/mais-pedidos?limite=12');
    return (json as List)
        .cast<Map<String, dynamic>>()
        .map((e) => e['produtoId'] as String)
        .toList(growable: false);
  }

  Future<List<AddOn>> fetchAddOns(String productId) async {
    final json = await _api.get('/public/produtos/$productId/adicionais');
    return (json as List)
        .cast<Map<String, dynamic>>()
        .map(AddOn.fromJson)
        .toList(growable: false);
  }
}
