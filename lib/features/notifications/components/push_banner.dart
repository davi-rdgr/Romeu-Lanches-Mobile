import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/push_messaging.dart';

/// Chave do navegador do app: o aviso entra no overlay dele, por cima de
/// qualquer tela, sem precisar de um `BuildContext`.
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Aviso no topo para uma notificação que chegou com o app aberto (o Android
/// não mostra o heads-up nesse caso). Some sozinho, com toque ou arrastando
/// para cima. Um aviso novo substitui o anterior.
void showPushBanner(
  OverlayState? overlay,
  ForegroundMessage message, {
  VoidCallback? onTap,
}) {
  if (overlay == null) return;
  _current?.remove();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _PushBanner(
      message: message,
      onTap: onTap,
      onDone: () {
        if (_current == entry) _current = null;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

OverlayEntry? _current;

class _PushBanner extends StatefulWidget {
  final ForegroundMessage message;
  final VoidCallback? onTap;
  final VoidCallback onDone;
  const _PushBanner({required this.message, required this.onDone, this.onTap});

  @override
  State<_PushBanner> createState() => _PushBannerState();
}

class _PushBannerState extends State<_PushBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -1.2),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
    Future.delayed(const Duration(seconds: 4), _close);
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    await _ctrl.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top + 8;
    final m = widget.message;
    return Positioned(
      left: 12,
      right: 12,
      top: top,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onTap: () {
            widget.onTap?.call();
            _close();
          },
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) < 0) _close();
          },
          child: Material(
            key: const Key('push-banner'),
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            color: const Color(0xFF2A1810),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE23725),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      m.type == 'PROMOCAO'
                          ? Icons.local_offer
                          : Icons.receipt_long,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.title != null)
                          Text(
                            m.title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (m.body != null)
                          Text(
                            m.body!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
