import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/auth/data/auth_controller.dart';
import 'package:romeu_lanches_mobile/features/auth/data/auth_repository.dart';
import 'package:romeu_lanches_mobile/features/auth/data/session.dart';
import 'package:romeu_lanches_mobile/features/auth/data/session_storage.dart';

/// JWT só com o payload (a assinatura não é conferida no app).
String jwt({
  required Duration idade,
  Duration validade = const Duration(days: 90),
}) {
  final iat = DateTime.now().subtract(idade);
  String b64(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'sub': 'cli-1', 'iat': iat.millisecondsSinceEpoch ~/ 1000, 'exp': iat.add(validade).millisecondsSinceEpoch ~/ 1000})}.assinatura';
}

/// Sessão deslizante: o app troca o token por um novo quando ele tem mais de um dia.
void main() {
  setUpAll(() => Hive.init(Directory.systemTemp.createTempSync('sessao').path));

  late List<http.Request> chamadas;
  late String tokenNovo;
  late int status;

  Future<AuthController> controller(String tokenAtual) async {
    final box = await Hive.openBox(
      's-${DateTime.now().microsecondsSinceEpoch}',
    );
    final storage = SessionStorage(box);
    await storage.write(
      Session.fromLogin(
        token: tokenAtual,
        name: 'Ana',
        cpf: '52998224725',
        phone: '53999990000',
      ),
    );
    late AuthController auth;
    final api = ApiClient(
      tokenProvider: () => auth.session.value?.token,
      onUnauthorized: () => auth.handleUnauthorized(),
      httpClient: MockClient((req) async {
        chamadas.add(req);
        return status == 200
            ? http.Response(
                jsonEncode({'token': tokenNovo, 'nome': 'Ana'}),
                200,
              )
            : http.Response('', status);
      }),
    );
    auth = AuthController(AuthRepository(api), storage);
    return auth;
  }

  setUp(() {
    chamadas = [];
    tokenNovo = jwt(idade: Duration.zero);
    status = 200;
  });

  test('token com mais de um dia é trocado e salvo', () async {
    final auth = await controller(jwt(idade: const Duration(days: 3)));
    await auth.renewIfNeeded();

    expect(chamadas.single.url.path, '/app/sessao/renovar');
    expect(auth.session.value!.token, tokenNovo);
    expect(auth.session.value!.cpf, '52998224725');
  });

  test('token recente não chama o backend', () async {
    final auth = await controller(jwt(idade: const Duration(hours: 2)));
    await auth.renewIfNeeded();
    expect(chamadas, isEmpty);
  });

  test('backend antigo (404) ou sem rede: fica com o token atual', () async {
    final atual = jwt(idade: const Duration(days: 3));
    final auth = await controller(atual);
    status = 404;
    await auth.renewIfNeeded();
    expect(auth.session.value!.token, atual);
  });

  test('401 na renovação desloga (cliente não existe mais)', () async {
    final auth = await controller(jwt(idade: const Duration(days: 3)));
    status = 401;
    await auth.renewIfNeeded();
    expect(auth.session.value, isNull);
  });
}
