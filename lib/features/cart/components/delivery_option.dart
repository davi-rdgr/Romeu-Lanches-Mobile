import 'package:flutter/material.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';

/// Linha de escolha (entrega / retirada). A escolhida ganha fundo pêssego,
/// borda laranja e a bolinha com o gradiente da marca, como os adicionais.
class DeliveryOption extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget title;
  final Widget subtitle;
  final Widget trailing;
  final IconData? icon;

  const DeliveryOption({
    super.key,
    required this.selected,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF1E6) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? Brand.orange.withValues(alpha: 0.55)
                  : const Color(0xFFF0E2D4),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              _Dot(selected: selected),
              const SizedBox(width: 12),
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 20,
                  color: selected ? Brand.accent : const Color(0xFFB39A88),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 1), subtitle],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool selected;

  const _Dot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: selected ? Brand.gradient : null,
        border: selected
            ? null
            : Border.all(color: const Color(0xFFD9C7B8), width: 1.6),
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
          : null,
    );
  }
}
