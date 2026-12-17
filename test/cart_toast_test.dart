import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:romeu_lanches_mobile/features/cart/components/cart_toast.dart';

/// O aviso "Adicionado ao carrinho" fica embaixo e não bloqueia toques.
void main() {
  testWidgets('aparece embaixo e deixa tocar no carrinho do topo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var carrinhoAberto = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => carrinhoAberto = true,
              ),
            ],
          ),
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showAddedToast(context),
                child: const Text('adicionar'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('adicionar'));
    await tester.pump(const Duration(milliseconds: 300));

    final toast = tester.getCenter(find.text('Adicionado ao carrinho'));
    expect(
      toast.dy,
      greaterThan(600),
      reason: 'fica na parte de baixo da tela',
    );

    await tester.tap(find.byIcon(Icons.shopping_cart));
    expect(carrinhoAberto, isTrue, reason: 'o aviso não tapa o carrinho');

    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Adicionado ao carrinho'), findsNothing);
  });
}
