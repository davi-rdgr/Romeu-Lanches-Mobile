import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:romeu_lanches_mobile/core/network/api_client.dart';
import 'package:romeu_lanches_mobile/core/network/api_exception.dart';
import 'package:romeu_lanches_mobile/features/notifications/data/push_messaging.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Notificações do cliente: registra o aparelho no backend (quem recebe o quê
/// é decidido lá), guarda a preferência de promoções e pede a permissão na
/// primeira abertura. Aceitar as notificações liga as promoções, que o cliente
/// pode desligar na aba Conta.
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
    _refreshSub = _push.onTokenRefresh.listen((_) => syncDevice());
  }

  static Future<Box> openBox() => Hive.openBox(_boxName);

  /// O cliente quer receber promoções (opcional; aviso de pedido é sempre).
  final acceptsPromos = signal(false);

  bool _loggedIn = false;

  /// Sessão mudou (também na abertura do app). Logado, o aparelho fica com a
  /// conta (avisos de pedido e promoções); sem login, só com as promoções.
  Future<void> onSessionChanged({required bool loggedIn}) async {
    _loggedIn = loggedIn;
    if (!loggedIn) _registeredToken = null;
    await syncDevice();
  }

  /// Envia token + preferência ao backend. Silencioso: falha não atrapalha o app.
  Future<void> syncDevice() async {
    final token = await _push.token();
    if (token == null) return;
    try {
      await _api.put(
        _loggedIn ? '/app/dispositivos' : '/public/dispositivos',
        authenticated: _loggedIn,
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

  /// Primeira abertura do app: pede a permissão uma vez só. Quem já tinha
  /// respondido antes desta versão e nunca mexeu na chave de promoções passa
  /// pela mesma regra (se a permissão já foi dada, o Android não pergunta de novo).
  Future<void> askOnFirstOpen() async {
    final asked = _box.get(_keyAsked, defaultValue: false) as bool;
    if (asked && _box.containsKey(_keyPromos)) return;
    await _box.put(_keyAsked, true);
    await _askPermission();
  }

  /// Depois de um pedido: se ainda não pediu (ex.: abriu antes desta versão).
  Future<void> afterOrderPlaced() async {
    if (_box.get(_keyAsked, defaultValue: false) as bool) return;
    await _box.put(_keyAsked, true);
    await _askPermission();
  }

  /// Aceitou as notificações e nunca escolheu na chave: promoções ligadas
  /// (desliga na aba Conta). Escolha feita na chave nunca é sobrescrita.
  Future<void> _askPermission() async {
    final granted = await _push.requestPermission();
    if (granted && !_box.containsKey(_keyPromos)) {
      acceptsPromos.value = true;
      await _box.put(_keyPromos, true);
    }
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
