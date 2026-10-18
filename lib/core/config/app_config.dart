/// Ajustes de rede do app. O endereco do backend fica no `AppEnvironment`
/// (`app_environment.dart`), escolhido por `--dart-define=ENV=...`.
class AppConfig {
  /// Intervalo do polling de acompanhamento do pedido. Continua valendo mesmo
  /// com o WebSocket ligado: o envio dos eventos e best-effort.
  static const orderPollingInterval = Duration(seconds: 10);

  /// Espera entre tentativas de reconexao do WebSocket.
  static const realtimeReconnectDelay = Duration(seconds: 5);

  static const requestTimeout = Duration(seconds: 20);
}
