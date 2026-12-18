import 'package:flutter_test/flutter_test.dart';
import 'package:romeu_lanches_mobile/core/support/whatsapp.dart';

void main() {
  test('link do WhatsApp com a mensagem pronta', () {
    final uri = whatsAppUri(
      '+55 (53) 99999-0000',
      message: 'Olá! Sobre o meu pedido #12:',
    );
    expect(uri.host, 'wa.me');
    expect(uri.path, '/5553999990000');
    expect(uri.queryParameters['text'], 'Olá! Sobre o meu pedido #12:');
  });

  test('número formatado para mostrar', () {
    expect(formatWhatsApp('5553999990000'), '(53) 99999-0000');
    expect(formatWhatsApp('5332221111'), '(53) 3222-1111');
    expect(formatWhatsApp('123'), '123');
  });
}
