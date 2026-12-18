import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';

/// Título de card no estilo da tela do produto: ícone no vermelho da marca e
/// nome na fonte de títulos.
class CardHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const CardHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Brand.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Brand.ink,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Ícone dentro de um círculo pêssego, para cards de informação (endereço,
/// retirada, pagamento).
class TintIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const TintIcon(this.icon, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Brand.tint,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.5, color: Brand.accent),
    );
  }
}
