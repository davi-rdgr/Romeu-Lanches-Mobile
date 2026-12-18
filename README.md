# Romeu Lanches — app do cliente (Flutter / Android)

Feito pela DRS Tecnologia, sobre o backend multi-loja (uFood).

## Ambientes (LOCAL / HML / PROD)

O backend é escolhido **em tempo de compilação** com `--dart-define=ENV=...`.
As URLs ficam num único lugar: [`lib/core/config/app_environment.dart`](lib/core/config/app_environment.dart).

| ENV     | API                                        | Selo na tela |
|---------|--------------------------------------------|--------------|
| `local` | `http://10.0.2.2:8080` (emulador) — default | `LOCAL`      |
| `hml`   | `https://COLOCAR-URL-HML` (ainda não existe) | `HML`        |
| `prod`  | `https://romeu-backend-2ms6.onrender.com`  | nenhum       |

O WebSocket (STOMP/SockJS) usa `<baseUrl>/ws`; o SockJS converte para `ws://`/`wss://` sozinho.

### Comandos

```sh
# Local — emulador Android (10.0.2.2 = a máquina host)
flutter run --dart-define=ENV=local

# Local — celular físico (máquina e celular na MESMA rede Wi-Fi)
flutter run --dart-define=ENV=local --dart-define=LOCAL_API_URL=http://192.168.8.4:8080
flutter run --dart-define=ENV=local --dart-define=LOCAL_API_URL=http://192.168.8.2:8080

# Homologação
flutter run --dart-define=ENV=hml

# Build de publicação (Play Store)
flutter build appbundle --dart-define=ENV=prod
```

> ⚠️ **O AAB/APK enviado à Play Store SEMPRE usa `--dart-define=ENV=prod`.**
> Sem `ENV` o app compila em `local` (nunca em produção por acidente) e mostra o selo `LOCAL`.
> O `flutter build appbundle` sem `ENV=prod` é recusado pelo Gradle (`android/app/build.gradle.kts`).

As configurações do VS Code (`.vscode/launch.json`) já trazem cada ambiente pronto.

### Celular físico

`localhost` não funciona no celular — lá ele é o próprio aparelho. Use o IP da sua
máquina na rede local (`ipconfig`) e:

1. passe `--dart-define=LOCAL_API_URL=http://<IP>:8080` (ou troque `_localBaseUrl` no `AppEnvironment`);
2. o Spring precisa escutar em todas as interfaces (padrão do Spring Boot), não só em `localhost`;
3. o Firewall do Windows precisa liberar a porta 8080 na entrada. Em rede marcada como
   "Pública" ele bloqueia por padrão. Teste abrindo `http://<IP>:8080` no navegador do celular.

### HTTP em claro (cleartext)

O Android 9+ bloqueia HTTP sem TLS. Só o build **debug** libera, via
`android/app/src/debug/res/xml/network_security_config.xml`. A liberação vale para qualquer
host, porque o Android não aceita faixa de IP e o IP da máquina muda com a rede. O build de
release não inclui esse arquivo e não usa `usesCleartextTraffic`: produção é só HTTPS.

Consequência: um APK **release** compilado com `ENV=local` não conversa com o backend
local por HTTP. Para distribuir um build de teste local, use `flutter build apk --debug --dart-define=ENV=local`.

Nada de segredos nos defines — eles ficam legíveis no binário. Apenas URLs.

## Loja (X-Loja)

O backend atende várias lojas. Toda requisição leva o header `X-Loja` com o slug da
loja deste app, definido em [`lib/core/config/store_brand.dart`](lib/core/config/store_brand.dart).
O padrão é o Romeu (`romeu-lanches` / "Romeu Lanches"), então os comandos acima não mudam.

O nome mostrado vem do backend (`/public/loja/identidade`); enquanto ele não responde,
vale o nome do build. Para gerar o app de outra loja com o mesmo código:

```sh
flutter build appbundle --dart-define=ENV=prod \
  --dart-define=LOJA=lancheria-x --dart-define=LOJA_NOME="Lancheria X"
```

(Na Play Store, cada loja precisa do seu próprio `applicationId`, ícone e nome — isso
fica no `android/`, não nos defines.)
