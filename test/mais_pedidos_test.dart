import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/catalog_controller.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/catalog_repository.dart';

/// Vitrine da tela inicial: ranking real quando o backend tem vendas; sem ele,
/// os primeiros do cardápio como "Destaques".
void main() {
  Map<String, dynamic> produto(String id, {bool disponivel = true}) => {
    'id': id,
    'categoriaId': 'c1',
    'nome': 'Produto $id',
    'preco': 10.0,
    'disponivel': disponivel,
  };

  CatalogController catalogo(Object? ranking) => CatalogController(
    CatalogRepository(
      ApiClient(
        tokenProvider: () => null,
        onUnauthorized: () {},
        httpClient: MockClient((req) async {
          final body = switch (req.url.path) {
            '/public/cardapio' => {
              'categorias': [
                {
                  'id': 'c1',
                  'nome': 'Lanches',
                  'ordem': 1,
                  'produtos': [
                    for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g'])
                      produto(id),
                    produto('fora', disponivel: false),
                  ],
                },
              ],
            },
            '/public/mais-pedidos' => ranking,
            _ => null,
          };
          return body == null
              ? http.Response('', 404)
              : http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
        }),
      ),
    ),
  );

  Future<void> carregar(CatalogController c) async {
    await c.load();
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  test(
    'com vendas: mostra o ranking na ordem, ignorando o que saiu do cardápio',
    () async {
      final c = catalogo([
        {'produtoId': 'g', 'quantidade': 40},
        {'produtoId': 'removido', 'quantidade': 30},
        {'produtoId': 'fora', 'quantidade': 20},
        {'produtoId': 'c', 'quantidade': 10},
      ]);
      await carregar(c);
      expect(c.highlightIsRanking.value, isTrue);
      expect(c.highlightedItems.value.map((i) => i.id), ['g', 'c']);
    },
  );

  test('sem vendas: os 6 primeiros do cardápio, como Destaques', () async {
    final c = catalogo(<Object>[]);
    await carregar(c);
    expect(c.highlightIsRanking.value, isFalse);
    expect(c.highlightedItems.value.map((i) => i.id), [
      'a',
      'b',
      'c',
      'd',
      'e',
      'f',
    ]);
  });

  test('backend antigo (404): também cai nos Destaques', () async {
    final c = catalogo(null);
    await carregar(c);
    expect(c.highlightIsRanking.value, isFalse);
    expect(c.highlightedItems.value, hasLength(6));
  });
}
