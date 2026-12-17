import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// O que o app usa do serviço de notificações. Uma interface só para os testes
/// trocarem o Firebase por um falso, e para o app seguir funcionando se o
/// Firebase não subir (sem `google-services.json`, por exemplo).
abstract interface class PushMessaging {
  /// Token deste app neste aparelho, ou `null` se não deu para obter.
  Future<String?> token();

  /// O Firebase pode trocar o token (reinstalação, limpeza de dados).
  Stream<String> get onTokenRefresh;

  /// Pede permissão para mostrar notificações (Android 13+). `true` se pode.
  Future<bool> requestPermission();

  /// Tipo (`PEDIDO`, `PROMOCAO`) da notificação que abriu o app, uma vez por toque.
  Stream<String> get onOpened;
}

/// Sem Firebase: nada a registrar, nada chega.
class NoPushMessaging implements PushMessaging {
  const NoPushMessaging();

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<bool> requestPermission() async => false;

  @override
  Stream<String> get onOpened => const Stream.empty();
}

class FirebasePushMessaging implements PushMessaging {
  final FirebaseMessaging _fcm;
  final _opened = StreamController<String>.broadcast();

  FirebasePushMessaging([FirebaseMessaging? fcm])
    : _fcm = fcm ?? FirebaseMessaging.instance {
    // App em segundo plano e o cliente tocou na notificação.
    FirebaseMessaging.onMessageOpenedApp.listen(_emit);
    // App fechado e aberto pela notificação.
    _fcm.getInitialMessage().then((m) {
      if (m != null) _emit(m);
    });
  }

  void _emit(RemoteMessage message) {
    final type = message.data['tipo'];
    if (type is String) _opened.add(type);
  }

  @override
  Future<String?> token() async {
    try {
      // O backend envia pelo token de registro (campo `token` da API HTTP v1).
      // O plugin marca getToken como obsoleto em favor do registro por FID,
      // mas o token continua sendo o alvo aceito pela API que usamos.
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } catch (e) {
      debugPrint('Notificações: sem token ($e)');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;

  @override
  Future<bool> requestPermission() async {
    try {
      final settings = await _fcm.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<String> get onOpened => _opened.stream;
}
