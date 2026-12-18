import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/config/store_brand.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/scaffold/view/app_shell.dart';

/// Abertura animada. A tela nativa do Android (antes do Flutter) é só a cor de
/// fundo, então a marca entra aqui já em alta, sem pulo:
/// 1. o logo da loja "estoura" com uma onda saindo por trás;
/// 2. slogan e o crédito da DRS sobem em sequência;
/// 3. na saída, o logo cresce e some enquanto o início aparece com um zoom leve.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _background = Color(0xFFFCF4E7);
  static const _brown = Color(0xFF371B10);
  static const _orange = Color(0xFFF25A0E);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final AnimationController _outro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  Animation<double> _interval(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _intro,
        curve: Interval(begin, end, curve: curve),
      );

  late final _logoScale = Tween(
    begin: 0.35,
    end: 1.0,
  ).animate(_interval(0.0, 0.5, Curves.easeOutBack));
  late final _logoFade = _interval(0.0, 0.25, Curves.easeOut);
  late final _logoTurn = Tween(
    begin: -0.12,
    end: 0.0,
  ).animate(_interval(0.0, 0.5, Curves.easeOutCubic));
  late final _ripple = _interval(0.15, 0.85, Curves.easeOutCubic);
  late final _tagline = _interval(0.35, 0.7, Curves.easeOutCubic);
  late final _footer = _interval(0.62, 1.0, Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    _intro.forward();

    // Carrega cardapio e dados da loja em paralelo com a animacao: as telas
    // tratam loading e erro por conta propria, entao nao esperamos aqui.
    deps.catalogFullDependencies.catalog.load();
    deps.storeFullDependencies.store.load();

    Future.delayed(const Duration(milliseconds: 2100), _leave);
  }

  Future<void> _leave() async {
    if (!mounted) return;
    await _outro.forward();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => const AppShell(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 1.04, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    // Primeira abertura: pede a permissão de notificação logo depois da
    // abertura (uma vez só; quem negar muda na aba Conta).
    Future.delayed(const Duration(milliseconds: 600), () {
      deps.notifications.askOnFirstOpen();
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _outro.dispose();
    super.dispose();
  }

  /// Sobe [offset] px e aparece conforme [t] vai de 0 a 1.
  Widget _rise(Animation<double> t, Widget child, {double offset = 18}) =>
      AnimatedBuilder(
        animation: t,
        builder: (_, child) => Opacity(
          opacity: t.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t.value) * offset),
            child: child,
          ),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final out = CurvedAnimation(parent: _outro, curve: Curves.easeInCubic);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _background,
        body: AnimatedBuilder(
          animation: out,
          builder: (_, child) => Opacity(opacity: 1 - out.value, child: child),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _logo(out),
                        const SizedBox(height: 18),
                        _rise(
                          _tagline,
                          Text(
                            'Seu lanche favorito, aqui.',
                            style: GoogleFonts.plusJakartaSans(
                              color: _brown.withValues(alpha: 0.7),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Crédito da DRS no rodapé, legível e separado da marca da loja.
                _rise(
                  _footer,
                  offset: 10,
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      children: [
                        Text(
                          'DESENVOLVIDO POR',
                          style: GoogleFonts.plusJakartaSans(
                            color: _brown.withValues(alpha: 0.55),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          StoreBrand.developer,
                          style: GoogleFonts.bricolageGrotesque(
                            color: _brown,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Logo do Romeu (ícone com o nome), com a onda saindo por trás.
  Widget _logo(Animation<double> out) {
    const width = 210.0;
    return SizedBox(
      width: width * 1.5,
      height: width * 1.5,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _ripple,
            builder: (_, _) {
              final t = _ripple.value;
              return Opacity(
                // Aparece e some (0 no começo e no fim da onda).
                opacity: math.sin(math.pi * t) * 0.45,
                child: Container(
                  width: width * (0.8 + t * 0.7),
                  height: width * (0.8 + t * 0.7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _orange, width: 2.5),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: Listenable.merge([_intro, out]),
            builder: (_, child) => Opacity(
              opacity: _logoFade.value,
              child: Transform.rotate(
                angle: _logoTurn.value * math.pi,
                child: Transform.scale(
                  scale: _logoScale.value * (1 + out.value * 0.12),
                  child: child,
                ),
              ),
            ),
            child: Image.asset(
              'assets/images/romeu_logo.png',
              width: width,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ],
      ),
    );
  }
}
