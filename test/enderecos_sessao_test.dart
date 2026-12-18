import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/auth/data/session.dart';

/// Com o cliente logado, a lista de endereços e a de pedidos são carregadas
/// uma vez só. Antes, o `effect` da sessão passava a observar o `isLoading`
/// dos controllers: cada carga terminada disparava outra, em loop, e a tela
/// de endereços vazia ficava no loading para sempre.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carrega endereços e pedidos uma vez ao abrir logado', () async {
    Hive.init(Directory.systemTemp.createTempSync('enderecos').path);
    final box = await Hive.openBox('session');
    await box.put(
      'current',
      const Session(token: 't', name: 'Ana', cpf: '1', phone: '1').toJson(),
    );

    final chamadas = <String, int>{};
    final client = MockClient((req) async {
      chamadas.update(req.url.path, (n) => n + 1, ifAbsent: () => 1);
      final Object body = switch (req.url.path) {
        '/app/enderecos' || '/app/pedidos' => [],
        _ => {},
      };
      return http.Response(jsonEncode(body), 200);
    });

    final d = await AppDependencies.create(httpClient: client);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(chamadas['/app/enderecos'], 1);
    expect(chamadas['/app/pedidos'], 1);
    expect(d.addressesFullDependencies.addresses.isLoading.value, isFalse);
  });
}
