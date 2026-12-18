import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/features/notifications/data/notifications_controller.dart';
import 'package:romeu_lanches_mobile/features/notifications/data/push_messaging.dart';

class _PushFalso implements PushMessaging {
  String? tokenAtual = 'fcm-token-1';
  int pedidosDePermissao = 0;
  bool permite = true;
  final refresh = StreamController<String>.broadcast();

  @override
  Future<String?> token() async => tokenAtual;

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Future<bool> requestPermission() async {
    pedidosDePermissao++;
    return permite;
  }

  @override
  Stream<String> get onOpened => const Stream.empty();

  @override
  Stream<ForegroundMessage> get onForeground => const Stream.empty();
}

/// Registro do aparelho, preferência de promoções e permissão.
void main() {
  late List<http.Request> requests;
  late _PushFalso push;
  late Box box;

  setUpAll(() => Hive.init(Directory.systemTemp.createTempSync('notif').path));

  setUp(() async {
    box = await Hive.openBox('notif-${DateTime.now().microsecondsSinceEpoch}');
    push = _PushFalso();
    requests = [];
  });

  NotificationsController controller() => NotificationsController(
    ApiClient(
      tokenProvider: () => 'jwt-cliente',
      onUnauthorized: () {},
      httpClient: MockClient((req) async {
        requests.add(req);
        return http.Response('', 204);
      }),
    ),
    push,
    box,
  );

  test('ao entrar, registra o aparelho com a preferência', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);

    final req = requests.single;
    expect(req.method, 'PUT');
    expect(req.url.path, '/app/dispositivos');
    expect(req.headers['Authorization'], 'Bearer jwt-cliente');
    final body = jsonDecode(req.body) as Map<String, dynamic>;
    expect(body['token'], 'fcm-token-1');
    expect(body['aceitaPromocoes'], isFalse);
  });

  test(
    'sem login, registra pela rota pública (só promoções), sem token de acesso',
    () async {
      final c = controller();
      await c.onSessionChanged(loggedIn: false);

      final req = requests.single;
      expect(req.method, 'PUT');
      expect(req.url.path, '/public/dispositivos');
      expect(req.headers['Authorization'], isNull);
      expect(jsonDecode(req.body)['token'], 'fcm-token-1');
    },
  );

  test('sem token do Firebase, não chama o backend', () async {
    push.tokenAtual = null;
    final c = controller();
    await c.onSessionChanged(loggedIn: true);
    await c.onSessionChanged(loggedIn: false);
    expect(requests, isEmpty);
  });

  test('ligar promoções pede permissão, salva e reenvia', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);
    requests.clear();

    await c.setAcceptsPromos(true);

    expect(push.pedidosDePermissao, 1);
    expect(box.get('aceitaPromocoes'), isTrue);
    expect(jsonDecode(requests.single.body)['aceitaPromocoes'], isTrue);
    // Lembra entre aberturas.
    expect(controller().acceptsPromos.value, isTrue);
  });

  test('permissão é pedida uma vez só, depois do primeiro pedido', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);

    await c.afterOrderPlaced();
    await c.afterOrderPlaced();

    expect(push.pedidosDePermissao, 1);
  });

  test(
    'pede ao abrir o app uma vez, e não pede de novo depois do pedido',
    () async {
      final c = controller();
      await c.onSessionChanged(loggedIn: true);

      await c.askOnFirstOpen();
      await c.askOnFirstOpen();
      await c.afterOrderPlaced();

      expect(push.pedidosDePermissao, 1);
      // Lembra entre aberturas.
      await controller().askOnFirstOpen();
      expect(push.pedidosDePermissao, 1);
    },
  );

  test('token novo do Firebase é reenviado', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);
    requests.clear();

    push.tokenAtual = 'fcm-token-2';
    push.refresh.add('fcm-token-2');
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(jsonDecode(requests.single.body)['token'], 'fcm-token-2');
  });

  test('depois do logout, o aparelho volta para a rota pública', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);
    await c.beforeLogout();
    requests.clear();

    await c.onSessionChanged(loggedIn: false);
    expect(requests.single.url.path, '/public/dispositivos');
    expect(requests.single.headers['Authorization'], isNull);
  });

  test('logout tira o aparelho, ainda com o token de acesso', () async {
    final c = controller();
    await c.onSessionChanged(loggedIn: true);
    requests.clear();

    await c.beforeLogout();

    final req = requests.single;
    expect(req.method, 'DELETE');
    expect(req.url.path, '/app/dispositivos');
    expect(req.url.queryParameters['token'], 'fcm-token-1');
    expect(req.headers['Authorization'], 'Bearer jwt-cliente');
  });
}
