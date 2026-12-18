import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';

/// Aviso de "adicionado à sacola": card branco embaixo, com o selo da marca e
/// o nome do item. Não bloqueia toques (dá para abrir a sacola por trás).
void showAddedToast(BuildContext context, {String? itemName}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) =>
        _CartToast(itemName: itemName, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _CartToast extends StatefulWidget {
  final String? itemName;
  final VoidCallback onDone;
  const _CartToast({required this.onDone, this.itemName});

  @override
  State<_CartToast> createState() => _CartToastState();
}

class _CartToastState extends State<_CartToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.8),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));

  /// O selo "estoura" um pouco depois do card chegar.
  late final Animation<double> _badge = Tween<double>(begin: 0.3, end: 1)
      .animate(
        CurvedAnimation(
          parent: _ctrl,
          curve: const Interval(0.35, 1, curve: Curves.elasticOut),
        ),
      );

  @override
  void initState() {
    super.initState();
    _ctrl.forward().then((_) async {
      await Future.delayed(const Duration(milliseconds: 1300));
      if (mounted) {
        await _ctrl.reverse();
        widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Embaixo, acima da barra de navegação: o topo fica livre para o ícone do
    // carrinho. IgnorePointer deixa tocar no que estiver por trás.
    final bottom = MediaQuery.of(context).padding.bottom + 96;
    final name = widget.itemName?.trim();
    return Positioned(
      left: 24,
      right: 24,
      bottom: bottom,
      child: IgnorePointer(
        child: Center(
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _opacity,
              // Material: o overlay não tem um, e sem ele o texto sai sublinhado.
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 360),
                  padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFF6E2CF)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x332A1810),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _badge,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            gradient: Brand.gradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Adicionado à sacola',
                              style: GoogleFonts.plusJakartaSans(
                                color: Brand.ink,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (name != null && name.isNotEmpty)
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Brand.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF1B9E54),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
