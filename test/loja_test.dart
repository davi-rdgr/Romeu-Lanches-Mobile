import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/config/store_brand.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/store/data/store_controller.dart';
import 'package:romeu_lanches_mobile/features/store/data/store_repository.dart';

/// O app diz ao backend de qual loja é (header X-Loja) e mostra o nome
/// cadastrado, caindo no nome do build quando o backend não tem a rota.
void main() {
  late List<http.BaseRequest> requests;

  ApiClient api({String? identidade}) {
    requests = [];
    return ApiClient(
      tokenProvider: () => null,
      onUnauthorized: () {},
      httpClient: MockClient((req) async {
        requests.add(req);
        final body = switch (req.url.path) {
          '/public/loja/identidade' => identidade,
          '/public/loja/status' => jsonEncode({'aberta': true}),
          '/public/loja/info' => jsonEncode({
            'taxaEntrega': 5,
            'tempoEstimadoMin': 30,
            'aceitaPix': true,
            'aceitaCartao': true,
            'aceitaDinheiro': true,
          }),
          '/public/loja/horarios' => jsonEncode([]),
          _ => null,
        };
        return body == null
            ? http.Response('', 404)
            : http.Response.bytes(utf8.encode(body), 200);
      }),
    );
  }

  test('toda requisição leva o X-Loja da loja do build', () async {
    await api().get('/public/loja/status');

    expect(StoreBrand.slug, 'romeu-lanches');
    expect(requests.single.headers['X-Loja'], 'romeu-lanches');
  });

  test('o nome da loja vem do backend depois do carregamento', () async {
    final store = StoreController(
      StoreRepository(
        api(identidade: jsonEncode({'nome': 'Romeu Lanches Centro'})),
      ),
    );
    expect(store.name.value, StoreBrand.name);

    await store.load();
    await Future<void>.delayed(Duration.zero);

    expect(store.name.value, 'Romeu Lanches Centro');
    expect(store.isOpen.value, isTrue);
  });

  test('logo cadastrado no painel vem junto com o nome', () async {
    final store = StoreController(
      StoreRepository(
        api(
          identidade: jsonEncode({
            'nome': 'Romeu',
            'logoUrl': 'https://x/lojas/a/logo/b/800.jpg',
          }),
        ),
      ),
    );
    await store.load();
    await Future<void>.delayed(Duration.zero);
    expect(store.logoUrl.value, 'https://x/lojas/a/logo/b/800.jpg');

    final semLogo = StoreController(
      StoreRepository(
        api(identidade: jsonEncode({'nome': 'Romeu', 'logoUrl': null})),
      ),
    );
    await semLogo.load();
    await Future<void>.delayed(Duration.zero);
    expect(semLogo.logoUrl.value, isNull);
  });

  test(
    'backend sem a rota de identidade: fica o nome do build e o resto carrega',
    () async {
      final store = StoreController(StoreRepository(api()));

      await store.load();
      await Future<void>.delayed(Duration.zero);

      expect(store.name.value, 'Romeu Lanches');
      expect(store.errorMessage.value, isNull);
      expect(store.isOpen.value, isTrue);
    },
  );
}
