import 'package:flutter/material.dart';

/// Paleta tirada do logo do Romeu (dez/2026): o gradiente vermelho → laranja do
/// ícone, o marrom do nome e o creme do "R".
abstract final class Brand {
  static const red = Color(0xFFD71B21);
  static const orange = Color(0xFFFF6B00);

  /// Meio do gradiente: texto e ícones de destaque sobre fundo claro.
  static const accent = Color(0xFFE5361A);

  static const ink = Color(0xFF371B10);
  static const muted = Color(0xFF8C6E5C);
  static const cream = Color(0xFFFCF4E7);

  /// Fundo leve de destaque (pílulas, selos, botão do carrinho).
  static const tint = Color(0xFFFFE6D6);

  static const disabled = Color(0xFFE6D5C1);

  static const gradient = LinearGradient(
    colors: [red, orange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Fundo dos botões principais: o gradiente da marca (cinza-creme quando
  /// desativado). Usado em `FilledButton.styleFrom(backgroundBuilder: ...)`.
  static Widget buttonBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final disabled = states.contains(WidgetState.disabled);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: disabled ? null : gradient,
        color: disabled ? Brand.disabled : null,
      ),
      child: child,
    );
  }
}
