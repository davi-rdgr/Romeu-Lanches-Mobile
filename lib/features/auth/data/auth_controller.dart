import 'package:romeu_lanches_mobile/features/auth/data/auth_repository.dart';
import 'package:romeu_lanches_mobile/features/auth/data/session.dart';
import 'package:romeu_lanches_mobile/features/auth/data/session_storage.dart';
import 'package:signals_flutter/signals_flutter.dart';

class AuthController {
  final AuthRepository _repository;
  final SessionStorage _storage;

  AuthController(this._repository, this._storage) {
    session.value = _storage.read();
  }

  final session = signal<Session?>(null);
  final isSubmitting = signal(false);

  late final isLoggedIn = computed(() => session.value != null);
  late final userName = computed(() => session.value?.name ?? '');
  late final clienteId = computed(() => session.value?.clienteId);

  Future<void> login({required String cpf, required String phone}) =>
      _run(() => _repository.login(cpf: cpf, phone: phone));

  Future<void> register({
    required String cpf,
    required String name,
    required String phone,
  }) => _run(() => _repository.register(cpf: cpf, name: name, phone: phone));

  Future<void> _run(Future<Session> Function() request) async {
    isSubmitting.value = true;
    try {
      final result = await request();
      session.value = result;
      await _storage.write(result);
    } finally {
      isSubmitting.value = false;
    }
  }

  bool _renewing = false;

  /// Renova o token se ele tem mais de um dia (ao abrir e ao voltar para o
  /// app). Quem usa o app não precisa entrar de novo; quem some por mais que a
  /// validade (90 dias) entra de novo. Falha de rede ou backend antigo: fica
  /// com o token atual; 401 já desloga pelo ApiClient.
  Future<void> renewIfNeeded() async {
    final current = session.value;
    if (current == null || !current.shouldRenew || _renewing) return;
    _renewing = true;
    try {
      final renewed = await _repository.renew(current);
      if (session.value?.token != current.token) return; // saiu ou trocou no meio
      session.value = renewed;
      await _storage.write(renewed);
    } catch (_) {
      // Tenta de novo na próxima abertura.
    } finally {
      _renewing = false;
    }
  }

  /// Roda antes de apagar a sessão, ainda com o token de acesso (ex.: tirar o
  /// aparelho das notificações desta conta).
  Future<void> Function()? beforeLogout;

  Future<void> logout() async {
    try {
      await beforeLogout?.call();
    } catch (_) {
      // Sair nunca falha por causa disso.
    }
    session.value = null;
    await _storage.clear();
  }

  /// Chamado pelo ApiClient em qualquer 401. Nao ha refresh token: a sessao
  /// morreu e o cliente precisa entrar de novo. O carrinho e preservado.
  void handleUnauthorized() {
    session.value = null;
    _storage.clear();
  }

  void dispose() {
    session.dispose();
    isSubmitting.dispose();
    isLoggedIn.dispose();
    userName.dispose();
    clienteId.dispose();
  }
}
