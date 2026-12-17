import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/cart/data/cart_item.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/catalog_controller.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/catalog_repository.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/menu_item.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/promotion.dart';
import 'package:romeu_lanches_mobile/features/home/components/promo_banner.dart';

/// Promoções no app: preço promocional do cardápio, carrinho e carrossel.
void main() {
  Map<String, dynamic> produto({double? promo}) => {
    'id': 'x1',
    'categoriaId': 'c1',
    'nome': 'Xis Bacon',
    'preco': 30.0,
    'precoPromocional': promo,
  };

  ApiClient api({bool comPromocoes = true}) => ApiClient(
    tokenProvider: () => null,
    onUnauthorized: () {},
    httpClient: MockClient((req) async {
      final body = switch (req.url.path) {
        '/public/cardapio' => {
          'categorias': [
            {
              'id': 'c1',
              'nome': 'Xis',
              'ordem': 1,
              'produtos': [produto(promo: 25.0)],
            },
          ],
        },
        '/public/promocoes' when comPromocoes => [
          {
            'id': 'p1',
            'produtoId': 'x1',
            'produtoNome': 'Xis Bacon',
            'titulo': 'Terça do Xis',
            'descricao': 'Só hoje',
            'precoOriginal': 30.0,
            'precoPromocional': 25.0,
            'imagemUrl': null,
            'fim': null,
          },
        ],
        _ => null,
      };
      return body == null
          ? http.Response('', 404)
          : http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
    }),
  );

  test('item em promoção usa o preço promocional; sem promoção, o cheio', () {
    final comPromo = MenuItem.fromJson(produto(promo: 25.0));
    final semPromo = MenuItem.fromJson(produto());

    expect(comPromo.hasPromo, isTrue);
    expect(comPromo.effectivePrice, 25.0);
    expect(semPromo.hasPromo, isFalse);
    expect(semPromo.effectivePrice, 30.0);
    // Promocional maior que o cheio não é promoção.
    expect(MenuItem.fromJson(produto(promo: 35.0)).effectivePrice, 30.0);
  });

  test('carrinho soma com o preço promocional', () {
    final item = CartItem(
      product: MenuItem.fromJson(produto(promo: 25.0)),
      quantity: 2,
      addOns: const [],
      note: '',
    );
    expect(item.unitPrice, 25.0);
    expect(item.subtotal, 50.0);
  });

  test('catálogo carrega as promoções e acha o item de cada uma', () async {
    final catalog = CatalogController(CatalogRepository(api()));
    await catalog.load();
    await Future<void>.delayed(Duration.zero);

    final promo = catalog.promotions.value.single;
    expect(promo.discountPercent, 17);
    expect(catalog.itemOf(promo)!.name, 'Xis Bacon');
  });

  test(
    'backend sem a rota de promoções: lista vazia, cardápio normal',
    () async {
      final catalog = CatalogController(
        CatalogRepository(api(comPromocoes: false)),
      );
      await catalog.load();
      await Future<void>.delayed(Duration.zero);

      expect(catalog.promotions.value, isEmpty);
      expect(catalog.allItems.value, hasLength(1));
      expect(catalog.errorMessage.value, isNull);
    },
  );

  testWidgets('carrossel mostra promoção, preço riscado e passa sozinho', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Promotion promo(String id, String titulo) => Promotion(
      id: id,
      productId: 'x1',
      productName: 'Xis Bacon',
      title: titulo,
      description: 'Só hoje, aproveite que é por tempo limitado',
      originalPrice: 30,
      promoPrice: 25,
    );
    final item = MenuItem.fromJson(produto(promo: 25.0));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PromoCarousel(
              slides: [
                (promo: promo('a', 'Terça do Xis'), item: item),
                (promo: promo('b', 'Combo da Galera'), item: item),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Terça do Xis'), findsOneWidget);
    expect(find.text('PROMOÇÃO −17%'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Combo da Galera'), findsOneWidget);
  });
}
