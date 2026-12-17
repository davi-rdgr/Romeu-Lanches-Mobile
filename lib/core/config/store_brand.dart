/// Qual loja este app atende e quem fez o app, num lugar só.
///
/// O app é da loja (Play Store em nome dela), mas o backend é um só para várias
/// lojas: cada requisição diz de qual loja é pelo header `X-Loja` com o [slug].
///
/// Padrão: Romeu Lanches. Uma versão para outra loja sai do mesmo código:
///
/// ```sh
/// flutter build appbundle --dart-define=ENV=prod \
///   --dart-define=LOJA=lancheria-x --dart-define=LOJA_NOME="Lancheria X"
/// ```
abstract final class StoreBrand {
  /// Identificador da loja no backend (o mesmo slug do painel da DRS).
  static const slug = String.fromEnvironment(
    'LOJA',
    defaultValue: 'romeu-lanches',
  );

  /// Nome mostrado antes do backend responder (abertura, título do app). Depois
  /// do carregamento, vale o nome cadastrado no backend.
  static const name = String.fromEnvironment(
    'LOJA_NOME',
    defaultValue: 'Romeu Lanches',
  );

  /// Quem desenvolveu o app (rodapé da conta e da abertura).
  static const developer = 'DRS Tecnologia';
}
