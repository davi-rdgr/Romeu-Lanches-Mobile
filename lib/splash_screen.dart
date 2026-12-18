import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/config/store_brand.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/scaffold/view/app_shell.dart';

/// Abertura animada. A tela nativa do Android (antes do Flutter) é só a cor de
/// fundo, então a marca entra aqui já em alta, sem pulo:
/// 1. o card do logo "estoura" com uma onda saindo por trás;
/// 2. nome, slogan e o crédito da DRS sobem em sequência;
/// 3. na saída, o logo cresce e some enquanto o início aparece com um zoom leve.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _background = Color(0xFFBF360C);

  /// Fundo do próprio JPG do logo: o card tem a mesma cor e a foto não aparece
  /// recortada nem esticada.
  static const _logoCream = Color(0xFFFEF7CB);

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
  late final _name = _interval(0.32, 0.65, Curves.easeOutCubic);
  late final _tagline = _interval(0.45, 0.78, Curves.easeOutCubic);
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
    return Scaffold(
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
                      const SizedBox(height: 26),
                      _rise(
                        _name,
                        Text(
                          StoreBrand.name,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.bricolageGrotesque(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _rise(
                        _tagline,
                        Text(
                          'Seu lanche favorito, aqui.',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.82),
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
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        StoreBrand.developer,
                        style: GoogleFonts.bricolageGrotesque(
                          color: Colors.white,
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
    );
  }

  Widget _logo(Animation<double> out) {
    const size = 150.0;
    return SizedBox(
      width: size * 1.9,
      height: size * 1.25,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Onda que sai de trás do card.
          AnimatedBuilder(
            animation: _ripple,
            builder: (_, _) {
              final t = _ripple.value;
              return Opacity(
                // Aparece e some (0 no começo e no fim da onda).
                opacity: math.sin(math.pi * t) * 0.5,
                child: Container(
                  width: size * (0.9 + t * 0.9),
                  height: size * (0.9 + t * 0.9),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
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
                  scale: _logoScale.value * (1 + out.value * 0.18),
                  child: child,
                ),
              ),
            ),
            child: Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _logoCream,
                borderRadius: BorderRadius.circular(34),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 30,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/burguer.jpg',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
