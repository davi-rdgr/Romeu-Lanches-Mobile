import 'package:flutter/material.dart';

/// Botão de voltar padrão do app: círculo pequeno, alinhado à esquerda, que
/// não estica mesmo dentro de listas e colunas esticadas.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  /// Fundo branco translúcido, para usar por cima de fotos.
  final bool overImage;

  const AppBackButton({super.key, this.onPressed, this.overImage = false});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: Material(
        color: overImage
            ? Colors.white.withValues(alpha: 0.92)
            : const Color(0XFFF2E9E0),
        shape: const CircleBorder(),
        elevation: overImage ? 2 : 0,
        shadowColor: const Color(0x332A1810),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 17,
              color: Color(0XFF2A1810),
              semanticLabel: 'Voltar',
            ),
          ),
        ),
      ),
    );
  }
}
