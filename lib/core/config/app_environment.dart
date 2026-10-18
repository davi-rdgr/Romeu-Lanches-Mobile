/// Ambiente do backend, escolhido em tempo de COMPILACAO via `--dart-define`.
///
/// | Ambiente | Comando                                                    |
/// |----------|------------------------------------------------------------|
/// | local    | `flutter run --dart-define=ENV=local` (ou sem define)      |
/// | hml      | `flutter run --dart-define=ENV=hml`                        |
/// | prod     | `flutter build appbundle --dart-define=ENV=prod`           |
///
/// **O AAB/APK enviado a Play Store SEMPRE usa `--dart-define=ENV=prod`.**
/// O `android/app/build.gradle.kts` recusa `bundleRelease` sem isso.
///
/// Regras a prova de esquecimento:
/// - sem `ENV` o app sobe em `local` — nunca cai em producao por acidente;
/// - fora de producao aparece um selo ("LOCAL"/"HML") no canto da tela;
/// - valor de `ENV` desconhecido derruba o app na inicializacao.
///
/// Aqui so ha URLs publicas — nada de segredo (o define fica no binario).
enum AppEnvironment {
  local('LOCAL'),
  hml('HML'),
  prod('PROD');

  const AppEnvironment(this.label);

  /// Nome curto exibido no selo de ambiente.
  final String label;

  // ---------------------------------------------------------------------------
  // URLs — o UNICO lugar do app onde o endereco do backend aparece.
  // ---------------------------------------------------------------------------

  /// LOCAL: Spring rodando na maquina de desenvolvimento.
  ///
  /// `localhost` NAO funciona no celular: no device, `localhost` e o proprio
  /// aparelho, nao a sua maquina.
  /// - Emulador Android: `http://10.0.2.2:8080` (alias do host no emulador) —
  ///   e o default.
  /// - Celular fisico: use o IP da maquina na rede local, ex.
  ///   `http://192.168.0.X:8080` (veja com `ipconfig`). A maquina e o celular
  ///   precisam estar na MESMA rede Wi-Fi, e o Firewall do Windows precisa
  ///   liberar a porta 8080 na entrada.
  ///
  /// Para nao editar codigo, o device fisico pode sobrescrever so a URL local:
  /// `flutter run --dart-define=ENV=local --dart-define=LOCAL_API_URL=http://192.168.0.X:8080`
  static const _localBaseUrl = 'http://10.0.2.2:8080';
  static const _localBaseUrlOverride = String.fromEnvironment('LOCAL_API_URL');

  /// HML: ambiente de homologacao ainda nao existe. Trocar pela URL real
  /// (HTTPS) quando for criado.
  static const _hmlBaseUrl = 'https://COLOCAR-URL-HML';

  /// PROD: backend publicado no Render.
  static const _prodBaseUrl = 'https://romeu-backend-2ms6.onrender.com';

  // ---------------------------------------------------------------------------

  static const _envDefine = String.fromEnvironment('ENV', defaultValue: 'local');

  /// Ambiente ativo deste build.
  static final AppEnvironment current = _parse(_envDefine);

  static AppEnvironment _parse(String value) {
    for (final env in values) {
      if (env.name == value.trim().toLowerCase()) return env;
    }
    throw StateError(
      'ENV="$value" invalido. Use --dart-define=ENV=local|hml|prod.',
    );
  }

  static bool get isProd => current == prod;
  static bool get isLocal => current == local;

  /// URL base da API REST (sem barra no final).
  static String get baseUrl => switch (current) {
    local => _localBaseUrlOverride.isNotEmpty
        ? _localBaseUrlOverride
        : _localBaseUrl,
    hml => _hmlBaseUrl,
    prod => _prodBaseUrl,
  };

  /// Endpoint STOMP/SockJS, na mesma origem da API.
  ///
  /// Fica em `http(s)://`, nao `ws(s)://`: o `StompConfig.sockJS` exige
  /// http/https e converte sozinho para `ws`/`wss` (em prod vira
  /// `wss://romeu-backend-2ms6.onrender.com/ws/...`).
  static String get websocketUrl => '$baseUrl/ws';
}
