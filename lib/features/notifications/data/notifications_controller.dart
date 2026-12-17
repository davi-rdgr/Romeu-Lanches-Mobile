import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/core/network/api_exception.dart';
import 'package:romeu_lanches_mobile/features/notifications/data/push_messaging.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Notificações do cliente: registra o aparelho no backend (quem recebe o quê
/// é decidido lá), guarda a preferência de promoções e pede a permissão na
/// hora certa — depois do primeiro pedido, quando o cliente entende para quê.
class NotificationsController {
  static const _boxName = 'notificacoes';
  static const _keyPromos = 'aceitaPromocoes';
  static const _keyAsked = 'permissaoPedida';

  final ApiClient _api;
  final PushMessaging _push;
  final Box _box;
  StreamSubscription<String>? _refreshSub;

  /// Token registrado no backend nesta sessão (para tirar no logout).
  String? _registeredToken;

  NotificationsController(this._api, this._push, this._box) {
    acceptsPromos.value = _box.get(_keyPromos, defaultValue: false) as bool;
  }

  static Future<Box> openBox() => Hive.openBox(_boxName);

  /// O cliente quer receber promoções (opcional; aviso de pedido é sempre).
  final acceptsPromos = signal(false);

  bool _loggedIn = false;

  /// Sessão mudou: ao entrar, registra o aparelho; ao sair (401), esquece.
  Future<void> onSessionChanged({required bool loggedIn}) async {
    _loggedIn = loggedIn;
    if (!loggedIn) {
      _registeredToken = null;
      await _refreshSub?.cancel();
      _refreshSub = null;
      return;
    }
    _refreshSub ??= _push.onTokenRefresh.listen((_) => syncDevice());
    await syncDevice();
  }

  /// Envia token + preferência ao backend. Silencioso: falha não atrapalha o app.
  Future<void> syncDevice() async {
    if (!_loggedIn) return;
    final token = await _push.token();
    if (token == null) return;
    try {
      await _api.put(
        '/app/dispositivos',
        body: {
          'token': token,
          'plataforma': 'android',
          'aceitaPromocoes': acceptsPromos.value,
        },
      );
      _registeredToken = token;
    } on ApiException {
      // Backend sem a rota (versão antiga) ou fora do ar: tenta na próxima.
    }
  }

  /// Antes do logout (ainda com o token de acesso): o aparelho para de receber
  /// avisos desta conta.
  Future<void> beforeLogout() async {
    final token = _registeredToken ?? await _push.token();
    if (token == null) return;
    try {
      await _api.delete(
        '/app/dispositivos?token=${Uri.encodeQueryComponent(token)}',
      );
    } on ApiException {
      // Sem problema: no próximo login o aparelho passa para a conta nova.
    }
    _registeredToken = null;
  }

  /// Primeira abertura do app: pede a permissão uma vez só.
  Future<void> askOnFirstOpen() async {
    if (_box.get(_keyAsked, defaultValue: false) as bool) return;
    await _box.put(_keyAsked, true);
    await _push.requestPermission();
    await syncDevice();
  }

  /// Depois de um pedido: se ainda não pediu (ex.: abriu antes desta versão).
  Future<void> afterOrderPlaced() async {
    if (_box.get(_keyAsked, defaultValue: false) as bool) return;
    await _box.put(_keyAsked, true);
    await _push.requestPermission();
    await syncDevice();
  }

  /// Chave "Receber promoções" da aba Conta.
  Future<void> setAcceptsPromos(bool value) async {
    acceptsPromos.value = value;
    await _box.put(_keyPromos, value);
    if (value) {
      await _box.put(_keyAsked, true);
      await _push.requestPermission();
    }
    await syncDevice();
  }

  void dispose() {
    _refreshSub?.cancel();
    acceptsPromos.dispose();
  }
}
