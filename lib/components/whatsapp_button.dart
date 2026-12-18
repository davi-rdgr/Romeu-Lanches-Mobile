import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/support/whatsapp.dart';

/// Botão "Falar com a loja" no WhatsApp, com mensagem pronta.
class WhatsAppButton extends StatelessWidget {
  static const green = Color(0xFF1FA855);

  final String number;
  final String label;
  final String? message;

  const WhatsAppButton({
    super.key,
    required this.number,
    this.label = 'Falar com a loja no WhatsApp',
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final ok = await openWhatsApp(number, message: message);
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Não foi possível abrir o WhatsApp. O número da loja é '
                  '${formatWhatsApp(number)}.',
                ),
              ),
            );
          }
        },
        icon: const Icon(Icons.chat_rounded, size: 19),
        label: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: green,
          side: const BorderSide(color: green, width: 1.4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
