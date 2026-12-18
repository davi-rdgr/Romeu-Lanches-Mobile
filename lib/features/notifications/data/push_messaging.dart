import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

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

  /// Notificação que chegou com o app aberto (o app mostra um aviso no topo).
  Stream<ForegroundMessage> get onForeground;
}

/// Título, texto e tipo de uma notificação recebida com o app aberto.
class ForegroundMessage {
  final String? title;
  final String? body;
  final String? type;
  const ForegroundMessage({this.title, this.body, this.type});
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

  @override
  Stream<ForegroundMessage> get onForeground => const Stream.empty();
}

class FirebasePushMessaging implements PushMessaging {
  /// Canal das notificações (o mesmo do `AndroidManifest`, para as que chegam
  /// com o app em segundo plano). Prioridade alta: aparece no topo da tela.
  static const _channel = AndroidNotificationChannel(
    'pedidos',
    'Pedidos e promoções',
    description: 'Andamento dos pedidos e promoções da loja',
    importance: Importance.high,
  );

  /// Com o app aberto o aviso visível é o do próprio app (no topo); a
  /// notificação vai só para a bandeja, sem som nem pop-up, para não duplicar.
  static const _quietChannel = AndroidNotificationChannel(
    'pedidos_app_aberto',
    'Avisos com o app aberto',
    description: 'Cópia na bandeja dos avisos mostrados dentro do app',
    importance: Importance.low,
  );

  final FirebaseMessaging _fcm;
  final _local = FlutterLocalNotificationsPlugin();
  final _opened = StreamController<String>.broadcast();
  final _foreground = StreamController<ForegroundMessage>.broadcast();

  FirebasePushMessaging([FirebaseMessaging? fcm])
    : _fcm = fcm ?? FirebaseMessaging.instance {
    // App em segundo plano e o cliente tocou na notificação.
    FirebaseMessaging.onMessageOpenedApp.listen(_emit);
    // App fechado e aberto pela notificação.
    _fcm.getInitialMessage().then((m) {
      if (m != null) _emit(m);
    });
    // App aberto: o Android não mostra sozinho, então o próprio app mostra.
    FirebaseMessaging.onMessage.listen(_showForeground);
  }

  /// Cria o canal e prepara as notificações locais. Chamar antes do runApp.
  Future<void> init() async {
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        // Tocou na notificação mostrada com o app aberto.
        onDidReceiveNotificationResponse: (r) {
          final type = r.payload;
          if (type != null && type.isNotEmpty) _opened.add(type);
        },
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_quietChannel);
      debugPrint('Notificações locais prontas');
    } catch (e) {
      debugPrint('Notificações locais indisponíveis: $e');
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final n = message.notification;
    debugPrint('Notificação com o app aberto: ${n?.title} | ${message.data}');
    if (n == null) return;
    _foreground.add(
      ForegroundMessage(
        title: n.title,
        body: n.body,
        type: message.data['tipo'] as String?,
      ),
    );
    // Mesma tag do servidor: o status novo do pedido substitui o anterior.
    final tag = message.data['tag'] as String?;
    try {
      await _local.show(
        id: (tag ?? message.messageId ?? n.hashCode.toString()).hashCode,
        title: n.title,
        body: n.body,
        payload: message.data['tipo'] as String?,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _quietChannel.id,
            _quietChannel.name,
            channelDescription: _quietChannel.description,
            importance: Importance.low,
            priority: Priority.low,
            icon: 'ic_notification',
            color: const Color(0xFFE5361A),
            tag: tag,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Não foi possível mostrar a notificação: $e');
    }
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

  @override
  Stream<ForegroundMessage> get onForeground => _foreground.stream;
}
