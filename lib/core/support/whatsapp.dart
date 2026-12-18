import 'package:url_launcher/url_launcher.dart';

/// Link do WhatsApp (`wa.me`) para o número da loja, com mensagem pronta.
/// [number] só com dígitos, com DDI e DDD (como o painel salva).
Uri whatsAppUri(String number, {String? message}) => Uri.https(
  'wa.me',
  '/${number.replaceAll(RegExp(r'\D'), '')}',
  {if (message != null && message.isNotEmpty) 'text': message},
);

/// Abre o WhatsApp (app ou site). `false` se o aparelho não conseguiu abrir.
Future<bool> openWhatsApp(String number, {String? message}) async {
  try {
    return await launchUrl(
      whatsAppUri(number, message: message),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

/// `5553999990000` → `(53) 99999-0000`; outros formatos voltam como vieram.
String formatWhatsApp(String number) {
  var d = number.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('55') && d.length >= 12) d = d.substring(2);
  return switch (d.length) {
    11 => '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}',
    10 => '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}',
    _ => number,
  };
}
